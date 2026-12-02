#Requires -Version 5.1
#Requires -Modules ActiveDirectory
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$CsvPath = (Join-Path $PSScriptRoot '02-usuarios.csv')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$domain = Get-ADDomain -Identity 'iso29.lan'
$root = $domain.DistinguishedName
$org = "OU=Empresa,$root"
$departmentsOU = "OU=Departamentos,$org"
$groupsOU = "OU=Grupos,$org"
$devicesOU = "OU=Equipos,$org"
$departments = @('Direccion', 'Administracion', 'Comercial', 'Produccion', 'SAT')
$rows = @(Import-Csv -LiteralPath $CsvPath -Encoding UTF8)
if ($rows.Count -eq 0) { throw 'El CSV no contiene usuarios.' }

$seen = @{}
foreach ($row in $rows) {
    if ($row.Sam -cnotmatch '^[a-z][a-z0-9.]{0,19}$' -or
        $row.Departamento -cnotin $departments -or
        [string]::IsNullOrWhiteSpace($row.Nombre) -or
        [string]::IsNullOrWhiteSpace($row.Apellidos) -or $seen.ContainsKey($row.Sam)) {
        throw "Fila no válida o duplicada para: $($row.Sam)"
    }
    $seen[$row.Sam] = $true
    $existing = Get-ADUser -Filter "SamAccountName -eq '$($row.Sam)'"
    $wantedOU = "OU=$($row.Departamento),$departmentsOU"
    if ($existing -and -not $existing.DistinguishedName.EndsWith(",$wantedOU", 'OrdinalIgnoreCase')) {
        throw "Ya existe $($row.Sam) fuera de la OU prevista. Revisar la coincidencia."
    }
}

$orgUnits = @(
    @{ Name = 'Empresa'; Path = $root }
    @{ Name = 'Departamentos'; Path = $org }
    @{ Name = 'Grupos'; Path = $org }
    @{ Name = 'Equipos'; Path = $org }
    @{ Name = 'Piloto'; Path = $devicesOU }
)
foreach ($dept in $departments) {
    $orgUnits += @{ Name = $dept; Path = $departmentsOU }
}

foreach ($o in $orgUnits) {
    $dn = "OU=$($o.Name),$($o.Path)"
    $exists = Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$dn'"
    if (-not $exists -and $PSCmdlet.ShouldProcess($dn, 'Crear OU')) {
        New-ADOrganizationalUnit @o -ProtectedFromAccidentalDeletion $true
    }
}

foreach ($dept in $departments) {
    $name = "GG-$dept"
    $existingGroup = Get-ADGroup -Filter "SamAccountName -eq '$name'"
    if ($existingGroup) {
        if ($existingGroup.GroupScope -ne 'Global' -or $existingGroup.GroupCategory -ne 'Security' -or
            -not $existingGroup.DistinguishedName.EndsWith(",$groupsOU", 'OrdinalIgnoreCase')) {
            throw "$name existe con un alcance, tipo o ruta diferente."
        }
    } elseif ($PSCmdlet.ShouldProcess($name, 'Crear grupo global de seguridad')) {
        New-ADGroup -Name $name -SamAccountName $name -GroupScope Global -GroupCategory Security -Path $groupsOU
    }
}

foreach ($row in $rows) {
    $group = "GG-$($row.Departamento)"
    $sam = $row.Sam
    $user = Get-ADUser -Filter "SamAccountName -eq '$sam'" -Properties MemberOf
    if (-not $user -and $PSCmdlet.ShouldProcess($sam, 'Crear cuenta ficticia')) {
        $password = Read-Host "Contraseña temporal de $sam" -AsSecureString
        $parameters = @{
            Name = "$($row.Nombre) $($row.Apellidos)"
            GivenName = $row.Nombre
            Surname = $row.Apellidos
            SamAccountName = $sam
            UserPrincipalName = "$sam@$($domain.DNSRoot)"
            Path = "OU=$($row.Departamento),$departmentsOU"
            AccountPassword = $password
            ChangePasswordAtLogon = $true
            Enabled = $true
        }
        try { New-ADUser @parameters }
        finally { $password.Dispose() }

        $user = Get-ADUser -Identity $sam -Properties MemberOf
        if (-not $user.Enabled) { throw "La cuenta $sam se creó deshabilitada. Revisar política y contraseña." }
    }

    $groupDn = "CN=$group,$groupsOU"
    if ((-not $user -or $user.MemberOf -notcontains $groupDn) -and
        $PSCmdlet.ShouldProcess($sam, "Agregar a $group")) {
        Add-ADGroupMember -Identity $group -Members $sam
    }
}
