# Virtualización y administración

**Necesidad.** Operar los servidores con acceso de emergencia, supervisión y cambios reproducibles.

**Tecnología, requisitos y alternativas.** Hyper-V y VirtualBox son hipervisores. Core y Desktop Experience son modalidades de Windows Server. RSAT ofrece módulos y consolas en el puesto de administración. WinRM transporta la ejecución remota de PowerShell y se protege con autenticación y firewall. WAC agrega un punto de gestión web.

**Estado y configuración.** El DC existente usa Desktop Experience. DC02 se planifica en Core. La consola permite el acceso inicial. Dentro del dominio, una cuenta administrativa autorizada prueba Kerberos al conectar por FQDN y registra la identidad de destino. El puesto de administración corresponde a una red de gestión autorizada.

**Pruebas.** Confirmar recursos asignados, `Test-WSMan dc02.iso29.lan` y `Invoke-Command -ComputerName dc02.iso29.lan -ScriptBlock { hostname; Get-Date }`. Probar que una cuenta sin delegación carece de permiso administrativo. Estado del ensayo en [E03](../evidencies/03/README.md).

**Retorno.** Mantener consola y configuración anterior de firewall y WinRM. Restaurar ámbitos y servicios si se rompe el acceso. Tras reponer el acceso, confirmar cuenta y nombre del destino.

**Fuentes.** Microsoft Windows Server 2025, consultadas el 01/12/2026. [Server Core](https://learn.microsoft.com/en-us/windows-server/administration/server-core/what-is-server-core) · [Windows Admin Center](https://learn.microsoft.com/en-us/windows-server/manage/windows-admin-center/overview) · [PowerShell Remoting](https://learn.microsoft.com/en-us/powershell/scripting/security/remoting/winrm-security). IA según el [README](../README.md).
