#Requires -Version 5.1
#Requires -Modules ActiveDirectory
[CmdletBinding()]
param([string[]]$DnsServers = @('192.168.29.13', '192.168.29.22'))

'Fecha: ' + (Get-Date -Format o)
'Equipo: ' + $env:COMPUTERNAME
Get-ADDomainController -Filter * | Select-Object HostName, IPv4Address, Site, IsGlobalCatalog, IsReadOnly
netdom.exe query fsmo

foreach ($server in $DnsServers) {
    "DNS: $server"
    Resolve-DnsName -Name '_ldap._tcp.dc._msdcs.iso29.lan' -Type SRV -Server $server -DnsOnly
    Resolve-DnsName -Name '_kerberos._tcp.dc._msdcs.iso29.lan' -Type SRV -Server $server -DnsOnly
}

repadmin.exe /replsummary
repadmin.exe /showrepl
dcdiag.exe /e /test:DNS
dcdiag.exe /e /test:Advertising
dcdiag.exe /e /test:SysVolCheck
w32tm.exe /monitor
