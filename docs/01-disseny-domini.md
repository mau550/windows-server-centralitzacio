# Entrega 1 · Diseño del dominio

## 1. Necesidad y resultado esperado

Conservar la LAN asignada y separar identidades, equipos, recursos y administración para los cinco departamentos de Alcoi.

## 2. Tecnología, requisitos y alternativas

Un bosque y un dominio reducen el coste operativo de una sola sede. Se mantiene `iso29.lan` y NetBIOS `ISO29` para evitar una migración. En una infraestructura nueva se elegiría un subdominio de un nombre DNS registrado por la empresa. Se utiliza AGDLP para archivos: cuentas → grupos globales departamentales → grupos locales de dominio por recurso → permisos. Las OU son límites de administración y vinculación de directivas.

## 3. Estado anterior, decisiones y configuración

| Activo | IP /24 | Papel |
|---|---|---|
| Router activo | 192.168.29.1 | Puerta y DHCP de laboratorio. |
| NAS | 192.168.29.10 | Copias en almacenamiento separado. |
| SRV-DC (DC01) | 192.168.29.13 | AD DS, DNS y GC. SMB departamental en el laboratorio. |
| Debian de pruebas | 192.168.29.16 | Cliente opcional de identidad. |
| CLI-WIN11 | 192.168.29.17 | Cliente previamente unido. |
| DC02 | 192.168.29.22 | Reserva propuesta, AD DS, DNS y GC. |
| CLI-WIN11-02 | 192.168.29.23 | Reserva propuesta, segundo cliente y piloto. |

Las dos reservas nuevas quedan fuera del rango DHCP documentado. Antes de asignarlas se contrasta el inventario, las reservas y concesiones del router y la tabla ARP. La falta de respuesta a ping no acredita una IP libre. Los clientes usan .13 y .22 tras la replicación. Al integrar DC02 usa .13 para DNS. Con ambos DC sanos cada uno usa el DNS de su compañero como preferente y el propio como alternativo. `Default-First-Site-Name` representa la sede Alcoi. Se deja prevista la asociación del prefijo de la LAN al sitio sin inventar enlaces WAN.

`Empresa/Departamentos` contiene `Direccion`, `Administracion`, `Comercial`, `Produccion` y `SAT`. Se crea SAT en paralelo al antiguo contenedor `Informatica` hasta revisar sus miembros, permisos y dependencias. Se conservan `Empresa/Equipos`, `Empresa/Grupos` y `Empresa/Administradores`. Se crea `Empresa/Equipos/Piloto` y se mantienen los DC en `Domain Controllers`. Grupos previstos: `GG-Comercial`, `DL-SMB-Comercial-RW`, `DL-SMB-Comercial-RO` y equivalentes por departamento. Cuentas ficticias por inicial y apellido, con `sAMAccountName` de hasta 20 caracteres y UPN con sufijo del dominio.

## 4. Pruebas, evidencias y conclusiones

Validar con `Get-ADOrganizationalUnit`, `Get-ADGroupMember`, `Get-ADComputer`, resolución SRV y comprobación de grupo efectivo. Un usuario de Comercial debe escribir en su recurso y recibir acceso denegado en Dirección. Los resultados nuevos figuran en [E02](../evidencies/02/README.md) y [E03](../evidencies/03/README.md). El [diagrama](../diagramas/topologia.md) muestra las dependencias.

## 5. Retorno, riesgos y limitaciones

Exportar GPO, ACL y pertenencias relevantes antes de mover objetos. Registrar el DN de origen. Revertir el movimiento y renovar sesión o directivas. Mantener el contenedor antiguo hasta verificar el alcance. Una réplica adicional en el mismo anfitrión cubre fallos de invitado. El anfitrión y el almacenamiento siguen siendo puntos comunes de fallo. En producción, el servicio de archivos se alojaría en un servidor miembro para reducir exposición del DC.

## 6. Fuentes y uso de IA

Microsoft, Windows Server 2025 y AD DS, consultado el 01/12/2026. [Diseño de AD DS](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/ad-ds-design-and-planning) · [Grupos de seguridad de AD](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/understand-security-groups). IA según el [README](../README.md).
