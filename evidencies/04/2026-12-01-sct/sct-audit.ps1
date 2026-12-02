$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$base = Split-Path $PSCommandPath
$dir = Join-Path $base 'SCT'
Start-Transcript -Path (Join-Path $base 'sct-audit.txt') -Force | Out-Null
try {
    Get-Date -Format o
    $env:COMPUTERNAME
    $official = Join-Path $dir 'MSFT-WS2025-v2602.PolicyRules'
    $converter = Join-Path $dir 'GPO2PolicyRules.exe'
    foreach ($binary in $converter,(Join-Path $dir 'PolicyRulesFileBuilder.exe')) {
        $sig = Get-AuthenticodeSignature $binary
        $sig | Select-Object Path,Status,@{n='Signer';e={$_.SignerCertificate.Subject}} | Format-List
        if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'Microsoft Corporation') {
            throw 'Firma Authenticode de una herramienta de SCT no validada.'
        }
    }
    Get-FileHash $official -Algorithm SHA256 | Format-List
    $actualRules = Join-Path $dir 'ISO29.PolicyRules'
    if (-not (Test-Path -LiteralPath $actualRules)) {
        $backup = Join-Path $dir ("GPO-ISO29-" + (Get-Date -Format yyyyMMddHHmmss))
        New-Item -ItemType Directory -Path $backup -Force | Out-Null
        Backup-GPO -All -Path $backup | Format-Table DisplayName,Id
        & $converter $backup $actualRules
        if ($LASTEXITCODE -or -not (Test-Path -LiteralPath $actualRules)) { throw 'Falló la conversión de GPO.' }
    }
    $exportedGpos = [xml](Get-Content -LiteralPath $actualRules -Raw)
    "ExportedGpoRules=$(@($exportedGpos.PolicyRules.ChildNodes).Count)"

    $securityPath = Join-Path $dir 'effective-security.inf'
    secedit.exe /export /mergedpolicy /cfg $securityPath /quiet
    if ($LASTEXITCODE) { throw 'Falló la exportación de seguridad efectiva.' }
    $template = @{}
    foreach ($line in Get-Content -LiteralPath $securityPath) {
        if ($line -match '^\s*([^=]+?)\s*=\s*(.*?)\s*$') { $template[$matches[1]] = $matches[2] }
    }
    $audit = @{}
    $auditPath = Join-Path $dir 'effective-audit.csv'
    auditpol.exe /backup "/file:$auditPath"
    if ($LASTEXITCODE) { throw 'Fallo al exportar la auditoría efectiva.' }
    $inclusion = @{ 'No Auditing'=0; 'Success'=1; 'Failure'=2; 'Success and Failure'=3 }
    Import-Csv -LiteralPath $auditPath | ForEach-Object {
        if ($_.'Subcategory GUID' -and $_.'Policy Target' -eq 'System') {
            $number = $_.'Setting Value'
            if ($number -notmatch '^[0-3]$' -and $inclusion.ContainsKey([string]$_.'Inclusion Setting')) {
                $number = $inclusion[$_.'Inclusion Setting']
            }
            if ([string]$number -match '^[0-3]$') { $audit[$_.'Subcategory GUID']=[string]$number }
        }
    }
    if ($audit.Count -lt 30) { throw 'La auditoría efectiva no produjo suficientes filas.' }
    $ad = Get-ADDefaultDomainPasswordPolicy -Identity iso29.lan
    $domain = @{
        MinimumPasswordLength=[string]$ad.MinPasswordLength
        PasswordComplexity=[string][int]$ad.ComplexityEnabled
        PasswordHistorySize=[string]$ad.PasswordHistoryCount
        LockoutBadCount=[string]$ad.LockoutThreshold
        ResetLockoutCount=[string]$ad.LockoutObservationWindow.TotalMinutes
        LockoutDuration=[string]$ad.LockoutDuration.TotalMinutes
        ClearTextPassword=[string][int]$ad.ReversibleEncryptionEnabled
    }

    function Read-RegValue([string]$key,[string]$value) {
        $path = "Registry::HKEY_LOCAL_MACHINE\$key"
        if (Test-Path -LiteralPath $path) {
            $registryKey = Get-Item -LiteralPath $path
            $stored = $registryKey.GetValue($value,$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
            if ($null -ne $stored) { return ($stored -join ',') }
        }
        return $null
    }

    $reference = [xml](Get-Content -LiteralPath $official -Raw)
    $roles = 'MSFT Windows Server 2025 v2602 - Domain Controller','MSFT Windows Server 2025 v2602 - Domain Security'
    $report = foreach ($rule in $reference.PolicyRules.ChildNodes | Where-Object PolicyName -in $roles) {
        $current = $null
        $expected = $null
        $label = $null
        $status = $null
        switch ($rule.LocalName) {
            'ComputerConfig' {
                $label = "$($rule.Key)\$($rule.Value)"
                $expected = [string]$rule.RegData
                if ($rule.RegType -in 'REG_DWORD','REG_SZ','REG_EXPAND_SZ') {
                    $current = Read-RegValue $rule.Key $rule.Value
                } else { $status = 'Revision manual de tipo de registro' }
            }
            'SecurityTemplate' {
                $entry = [string]$rule.LineItem
                if ($entry -match '^([^=]+)=(.*)$') {
                    $label = $matches[1].Trim()
                    $expected = $matches[2].Trim()
                    if ($domain.ContainsKey($label) -and $rule.PolicyName -like '*Domain Security') {
                        $current = $domain[$label]
                    } elseif ($label -like 'MACHINE\*' -and $expected -match '^4,([0-9]+)$') {
                        $expected = $matches[1]
                        $sub = $label.Substring(8)
                        $idx = $sub.LastIndexOf('\')
                        $current = Read-RegValue $sub.Substring(0,$idx) $sub.Substring($idx+1)
                    } elseif ($template.ContainsKey($label)) {
                        $current = $template[$label]
                        if ($label -like 'Se*Right' -or $label -like 'Se*Privilege') {
                            $expected = (($expected -split ',' | ForEach-Object Trim | Sort-Object) -join ',')
                            $current = (($current -split ',' | ForEach-Object Trim | Sort-Object) -join ',')
                        }
                    }
                } elseif ($entry -match '^"([^"]+)",([0-9]+),') {
                    $label = "StartType/$($matches[1])"
                    $expected = $matches[2]
                    $current = Read-RegValue "SYSTEM\CurrentControlSet\Services\$($matches[1])" 'Start'
                } else {
                    $label = $entry
                    $status = 'Revision manual de plantilla'
                }
            }
            'AuditSubcategory' {
                $label = $rule.Name
                $expected = [string]$rule.Setting
                $current = $audit[$rule.GUID]
            }
            default { continue }
        }
        if (-not $status) {
            $status = if ($null -eq $current) { 'Sin valor explicito observado' }
                      elseif ([string]$current -eq [string]$expected) { 'Coincide' }
                      else { 'Difiere' }
        }
        [pscustomobject]@{
            Perfil=$rule.PolicyName
            Tipo=$rule.LocalName
            Control=$label
            Referencia=$expected
            Observado=$current
            Resultado=$status
        }
    }
    $report | Export-Csv (Join-Path $dir 'comparacion.csv') -NoTypeInformation -Encoding UTF8
    "BaselineControls=$(@($report).Count)"
    $report | Group-Object Tipo,Resultado | Sort-Object Name | Format-Table Count,Name
    $report | Where-Object { $_.Control -match 'MinimumPasswordLength|LockoutBadCount|LDAPServerIntegrity|LdapEnforceChannelBinding|RequireSecuritySignature|EnableFirewall|AuditReceivingNTLM|User Account Management|Kerberos Authentication|MaxSize' } |
        Format-List Control,Referencia,Observado,Resultado
    Get-NetFirewallProfile -PolicyStore ActiveStore | Format-Table Name,Enabled,DefaultInboundAction,DefaultOutboundAction
    Get-SmbServerConfiguration | Format-List EnableSMB1Protocol,EnableSMB2Protocol,RequireSecuritySignature,EncryptData,EnableAuthRateLimiter,Smb2DialectMin
    Get-SmbShare -Name Comercial | Format-List Name,EncryptData
} catch { Write-Host ($_ | Out-String); throw }
finally { Stop-Transcript | Out-Null }
