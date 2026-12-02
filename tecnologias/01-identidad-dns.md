# Identidad y DNS

**Necesidad.** Una identidad por trabajador y un método consistente para localizar los servicios.

**Tecnología, requisitos y alternativas.** AD DS mantiene objetos y sus relaciones. DNS anuncia servicios por SRV. El cliente obtiene un TGT y luego un ticket para el SPN del servicio. LDAP consulta el directorio, con autenticación y protección de transporte según el cliente. NTLM queda como mecanismo de compatibilidad auditado. Debian con SSSD y macOS con Utilidad de Directorios tienen requisitos y administración propios.

**Estado y configuración.** El bosque existente usa `iso29.lan`. Se mantienen la IP .13, la red /24 y el nombre SRV-DC. El segundo DNS se planifica tras comprobar replicación. DHCP puede entregar DNS interno a equipos dinámicos. Se mantiene una sola autoridad DHCP en la LAN.

**Pruebas.** Consulta SRV, canal seguro, ticket y un acceso permitido y otro denegado. La prueba histórica y los nuevos criterios se enlazan desde la [entrega 2](../docs/02-implantacio-ad.md).

**Retorno.** Consola, copia compatible con AD, registro DNS previo y comprobación del canal seguro tras una reversión.

**Fuentes.** Microsoft Windows Server 2025 y Kerberos, consultadas el 01/12/2026. [AD DS](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/virtual-dc/active-directory-domain-services-overview) · [Kerberos](https://learn.microsoft.com/en-us/windows-server/security/kerberos/kerberos-authentication-overview). IA según el [README](../README.md).
