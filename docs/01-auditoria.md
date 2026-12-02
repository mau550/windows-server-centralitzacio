# Entrega 1 · Auditoría del laboratorio

## 1. Qué se revisó antes de tocar el dominio

Antes de tocar el DNS o añadir un controlador, se revisaron las direcciones, los roles y la versión de Windows de los equipos que ya estaban en el dominio. Esa revisión sirvió para fijar el punto de partida y preparar la vuelta atrás.

## 2. Compatibilidad de los clientes

Windows 11 Pro, Enterprise y Education admiten la unión a AD DS, incluidas variantes compatibles como Pro Education y Pro for Workstations. Home carece de unión tradicional. Para un equipo Home autorizado se pueden usar SMB con credenciales corporativas y permisos por grupo desde la LAN, o un servicio web/VDI gestionado. Se verifica la compatibilidad con la firma, se evita persistir credenciales y se mantiene SMB fuera de Internet.

Debian puede descubrir el dominio con realmd y usar adcli para la unión y SSSD para identidad, Kerberos, NSS y PAM. Winbind es una alternativa de Samba cuando interesa especialmente integrar un servidor de archivos Samba. macOS puede vincularse mediante Utilidad de Directorios y configurar el login según el conector de AD. Finder puede abrir SMB con una identidad autorizada incluso sin vinculación. Los tres aspectos se evalúan por separado: inicio de sesión, acceso a archivos y administración. Una GPO de Windows no transforma Debian o macOS en clientes Windows administrados. SSSD puede interpretar determinadas reglas AD de acceso. Para aplicar configuración general se emplean herramientas propias como Ansible o MDM.

## 3. Inventario inicial

| Activo | Resultado documentado el 22/11/2026 |
|---|---|
| `srv-dc` | Server 2025 Standard Evaluation, compilación 26100, Desktop Experience, IP fija 192.168.29.13/24. Ya promovido en la práctica anterior. |
| `cli-win11` | Windows 11 Pro 23H2, compilación 22631.2861, IP 192.168.29.17/24, DNS 192.168.29.13 y canal seguro verificado. |
| `iso29.lan` | Dominio y bosque del laboratorio anterior. El SRV LDAP ya apuntaba a `srv-dc.iso29.lan`. |
| Router / almacenamiento | Router activo .1, DHCP histórico .100–.200 y NAS de copias .10. |

Antes de cambiar más elementos se registra el estado desde los invitados. Windows 11 Pro 23H2 terminó el soporte en noviembre de 2025. Se limita al laboratorio aislado y se propone 25H2 para las pruebas que requieran una versión mantenida, previa comprobación de compatibilidad y respaldo.

## 4. Comprobaciones de red y DNS

Desde cliente y servidor se usan `Get-NetIPConfiguration`, `Get-DnsClientServerAddress`, `Get-Date` y `w32tm /query /status`. Desde el cliente se validan `Test-NetConnection 192.168.29.13 -Port 53`, `Resolve-DnsName srv-dc.iso29.lan -Server 192.168.29.13` y `Resolve-DnsName _ldap._tcp.dc._msdcs.iso29.lan -Type SRV -Server 192.168.29.13`. Una consulta de un nombre inexistente a ese mismo servidor debe devolver NXDOMAIN. La prueba de VirtualBox confirmó la resolución de A y SRV desde CLI-WIN11 y la conexión al puerto TCP/389. La consulta de un nombre inexistente devolvió NXDOMAIN. [Comprobación de DNS](../evidencies/01/2026-12-01-virtualbox-dns.txt)

## 5. Retorno, riesgos y limitaciones

Para cambios futuros, registrar DNS, interfaz, hora y rutas, comprobar acceso por consola y guardar una copia de estado del sistema. Con el único DC ya existente, una copia IFM histórica sirve como medio de instalación y no como restauración del bosque. Para la práctica anterior solo se documenta el estado previo a promoción que está registrado. Para este trabajo el punto de partida incluye AD activo. En QEMU los discos originales son bases VDI de solo lectura y cada invitado usa una capa de escritura independiente. Se ha guardado además una copia del VDI de SRV-DC en el directorio privado de trabajo del anfitrión, con [los dos SHA-256 coincidentes](../evidencies/01/2026-12-01-punto-retorno.txt). Para volver al punto de partida del ensayo, apagar el invitado, comprobar el hash de la copia y crear una capa nueva con esa copia como base. Arrancarla aislada y recuperar acceso de administración por consola. Antes de reconectar un DC, se aplica el plan compatible con AD de la entrega 4.

## 6. Fuentes

Consultadas el 01/12/2026. Microsoft, Windows 11, [requisitos por edición](https://learn.microsoft.com/en-us/windows/security/licensing-and-edition-requirements) y [ciclo de vida](https://learn.microsoft.com/en-us/lifecycle/products/windows-11-home-and-pro). Debian 13, [SSSD AD](https://packages.debian.org/en/trixie/sssd-ad). Apple, [integración de AD en macOS](https://support.apple.com/guide/directory-utility/integrate-active-directory-diru39a25fa2/mac).
