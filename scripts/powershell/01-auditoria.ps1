#Requires -Version 5.1
[CmdletBinding()]
param([string]$DnsServer = '192.168.29.13')

'Fecha: ' + (Get-Date -Format o)
'Equipo: ' + $env:COMPUTERNAME
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, BuildNumber
Get-CimInstance Win32_ComputerSystem | Select-Object Name, Domain, PartOfDomain
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' |
    Select-Object EditionID, InstallationType, DisplayVersion, UBR
Get-NetIPConfiguration
Get-DnsClientServerAddress -AddressFamily IPv4
Get-TimeZone | Select-Object Id, DisplayName
w32tm.exe /query /status
Test-NetConnection -ComputerName $DnsServer -Port 53
Resolve-DnsName -Server $DnsServer -Name 'srv-dc.iso29.lan' -Type A -DnsOnly
Resolve-DnsName -Server $DnsServer -Name '_ldap._tcp.dc._msdcs.iso29.lan' -Type SRV -DnsOnly
Resolve-DnsName -Server $DnsServer -Name '_kerberos._tcp.dc._msdcs.iso29.lan' -Type SRV -DnsOnly
$negative = "ausente-$([guid]::NewGuid().ToString('N')).iso29.lan"
try {
    Resolve-DnsName -Server $DnsServer -Name $negative -Type A -DnsOnly -ErrorAction Stop
    Write-Warning 'La consulta de control obtuvo respuesta. Revisar la zona y comodines.'
} catch {
    "Resultado de consulta negativa: $($_.FullyQualifiedErrorId)"
}
