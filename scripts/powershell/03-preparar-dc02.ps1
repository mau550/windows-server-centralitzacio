#Requires -Version 5.1
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet('Diagnostico', 'ConfigurarRed', 'Unir', 'Promover')]
    [string]$Accion = 'Diagnostico',
    [string]$Interfaz
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$domain = 'iso29.lan'
$source = 'srv-dc.iso29.lan'
$dns = '192.168.29.13'
$ip = '192.168.29.22'
$gateway = '192.168.29.1'

if ($env:COMPUTERNAME -ne 'DC02') {
    throw 'Este script solo se ejecuta en DC02. Comprueba el nombre y reinicia si acabas de cambiarlo.'
}

$os = Get-CimInstance Win32_OperatingSystem
if ($os.ProductType -eq 1 -or [int]$os.BuildNumber -ne 26100) {
    throw 'Se esperaba un invitado Windows Server 2025.'
}

$computer = Get-CimInstance Win32_ComputerSystem
if ($computer.PartOfDomain -and $computer.Domain -ne $domain) {
    throw 'El servidor pertenece a otro dominio. Revisar la máquina seleccionada.'
}

if ($Accion -eq 'Diagnostico') {
    Get-Date -Format o
    $os | Select-Object Caption, Version, BuildNumber
    $computer | Select-Object Name, Domain, PartOfDomain
    Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' |
        Select-Object InstallationType, EditionID, UBR
    Get-NetIPConfiguration
    w32tm.exe /query /status
    return
}

if ($os.ProductType -eq 2) {
    throw 'DC02 ya es controlador. Usar el diagnóstico y la comprobación de replicación.'
}

if ($Accion -eq 'ConfigurarRed') {
    if (-not $Interfaz) {
        throw 'Indica -Interfaz con el nombre exacto de la NIC de laboratorio.'
    }
    $nics = @(Get-NetAdapter | Where-Object Name -eq $Interfaz)
    if ($nics.Count -ne 1) {
        throw 'El nombre debe corresponder a una única NIC.'
    }
    $nic = $nics[0]
    if ($nic.Status -ne 'Up') {
        throw 'La NIC elegida no está activa.'
    }
    $manual = @(Get-NetIPAddress -InterfaceIndex $nic.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Where-Object PrefixOrigin -eq Manual)
    if (@($manual | Where-Object { $_.IPAddress -ne $ip -or $_.PrefixLength -ne 24 }).Count) {
        throw 'La NIC tiene otra IP fija. Revisar el estado inicial y su retorno antes de cambiarla.'
    }
    $defaultRoute = @(Get-NetRoute -InterfaceIndex $nic.ifIndex -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue)
    if ($manual.Count -and @($defaultRoute | Where-Object NextHop -ne $gateway).Count) {
        throw 'La NIC tiene una puerta de enlace manual distinta.'
    }
    if ($PSCmdlet.ShouldProcess($Interfaz, "Configurar $ip/24 con DNS $dns")) {
        if (-not $manual.Count) {
            Set-NetIPInterface -InterfaceIndex $nic.ifIndex -AddressFamily IPv4 -Dhcp Disabled
            New-NetIPAddress -InterfaceIndex $nic.ifIndex -AddressFamily IPv4 -IPAddress $ip -PrefixLength 24 -DefaultGateway $gateway
        } elseif (-not $defaultRoute.Count) {
            New-NetRoute -InterfaceIndex $nic.ifIndex -DestinationPrefix '0.0.0.0/0' -NextHop $gateway
        }
        Set-DnsClientServerAddress -InterfaceIndex $nic.ifIndex -ServerAddresses $dns
    }
    return
}

$address = Get-NetIPAddress -IPAddress $ip -AddressFamily IPv4
$servers = (Get-DnsClientServerAddress -InterfaceIndex $address.InterfaceIndex -AddressFamily IPv4).ServerAddresses
if (-not $servers -or $servers[0] -ne $dns) {
    throw "Antes de continuar, el DNS inicial de DC02 debe ser $dns."
}
$srv = Resolve-DnsName -Server $dns -Name "_ldap._tcp.dc._msdcs.$domain" -Type SRV -DnsOnly
if (-not ($srv | Where-Object { $_.Type -eq 'SRV' -and $_.NameTarget.TrimEnd('.') -eq $source })) {
    throw "El DNS no devuelve al controlador inicial $source."
}

if ($Accion -eq 'Unir') {
    if ($computer.PartOfDomain) {
        'DC02 ya pertenece al dominio. Verifica el canal seguro antes de promoverlo.'
    } elseif ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, "Unir a $domain y reiniciar")) {
        Add-Computer -DomainName $domain -Credential (Get-Credential) -Restart
    }
    return
}

if (-not $computer.PartOfDomain -or -not (Test-ComputerSecureChannel -Server $source)) {
    throw 'Primero se debe unir DC02 al dominio y validar su canal seguro.'
}
if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, 'Instalar AD DS y promover DC02 con DNS')) {
    $roles = Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
    if (-not $roles.Success) { throw 'La instalación del rol AD DS falló.' }
    if ($roles.RestartNeeded -eq 'Yes') { throw 'Reinicia y comprueba el rol antes de promover.' }
    $credential = Get-Credential
    $dsrm = Read-Host 'Contraseña DSRM de DC02' -AsSecureString
    try {
        Install-ADDSDomainController -DomainName $domain -InstallDns -ReplicationSourceDC $source -Credential $credential -SafeModeAdministratorPassword $dsrm
    } finally {
        $dsrm.Dispose()
    }
}
