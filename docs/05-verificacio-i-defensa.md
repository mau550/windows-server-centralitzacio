# Matriz de verificación y defensa individual

| Entrega y punto | Cobertura y estado |
|---|---|
| 1.1–1.5 | [Justificación](01-justificacio.md), [auditoría](01-auditoria.md) y [diseño](01-disseny-domini.md). Se identifica la edición histórica y se conserva la LAN. |
| 1.6 | Ejecutado en VirtualBox. CLI-WIN11 resolvió A y SRV LDAP/Kerberos, conectó a TCP/389 y obtuvo NXDOMAIN en el control negativo. [E01](../evidencies/01/README.md) |
| 1.7 | Copia del VDI de SRV-DC verificada con SHA-256. Windows Server Backup generó además un punto con estado del sistema. Se ejercitó el retorno de un archivo en aislamiento. [E01](../evidencies/01/README.md) · [E04](../evidencies/04/README.md) |
| 1+ | Comparación ejecutada en los dos DC. Desktop usó 1937 MiB de RAM y 15,54 GiB de C:. Core usó 1404 MiB y 8,27 GiB en las muestras del laboratorio. [Medición](../evidencies/01/2026-12-01-virtualbox-core-desktop.txt) |
| 2.1–2.3 | [Dominio y autenticación](02-implantacio-ad.md). Conceptos, flujos y política razonada. |
| 2.4–2.5 | Promoción histórica y comprobación actual en VirtualBox. SRV-DC publicó el dominio y superó Connectivity, Advertising, SysVolCheck, NetLogons y Services. [E02](../evidencies/02/README.md) |
| 2.6 | Ejecutado. Se crearon SAT, el grupo GG-SAT y las cinco cuentas del CSV con sus grupos departamentales y cambio de contraseña inicial. [E02](../evidencies/02/README.md) |
| 2.7–2.9 | Dos clientes Windows 11 incorporados a `iso29.lan` y con canal comprobado. Sesiones de SAT y Comercial con grupos efectivos, TGT y TGS CIFS. Mínimo de 14 caracteres, bloqueo de una cuenta ficticia y evento 4740 comprobados. [E02](../evidencies/02/README.md) · [E03](../evidencies/03/README.md) |
| 2+ | Importación PowerShell validada con `-WhatIf` y ejecución real. Debian 13 unido a `iso29.lan` en VirtualBox con realmd y SSSD. Kerberos verificado para dos cuentas. PAM permitió a SAT y denegó a Comercial. Desde Debian, la cuenta de SAT listó su recurso SMB y recibió acceso denegado en Comercial. [E02](../evidencies/02/README.md) · [Prueba de Debian](../evidencies/02/2026-12-02-virtualbox-debian-dominio.txt) |
| 3.1–3.4 | [DC02](03-dc02-replicacio.md) y [GPO, SMB, LAPS](03-gpo-smb-laps.md) cubren teoría, dependencias y alcance. |
| 3.5 | Ejecutado en VirtualBox. Primer arranque de DC02 en Windows Server 2025 Standard Evaluation Core. [E03](../evidencies/03/README.md) |
| 3.6–3.10 | DC02 promovido y SYSVOL sincronizado. `repadmin` muestra 0 de 5 fallos en ambos sentidos. Durante la parada reversible de SRV-DC, el piloto localizó DC02 y obtuvo un ticket nuevo. SMB de SRV-DC dejó de responder. Tras el retorno, se comprobó el mismo ObjectGUID para los grupos temporales en ambas direcciones. [E03](../evidencies/03/README.md) |
| 3.11–3.13 | Tres GPO efectivas en el piloto, con CLI-WIN11 como control. Cinco recursos SMB configurados y resultados de escritura, solo lectura y denegación comprobados en Comercial. LAPS cifrado, recuperación delegada y rotación verificadas. [E03](../evidencies/03/README.md) |
| 3+ | Windows Server 2025 Core instalado en DC02. Administración con WinRM y Kerberos desde SRV-DC comprobada después de la instalación y configuración inicial por consola. [E03](../evidencies/03/README.md) |
| 4.1–4.3 | [Informe final](04-informe-final.md). Baselines, riesgos por servicio y modelo WHfB. |
| 4.4 | Copia de los volúmenes críticos y estado del sistema con Windows Server Backup. Recuperación real de un archivo en una VM sin NIC en 11,6 s, con SHA-256, longitud y ACL coincidentes. [E04](../evidencies/04/README.md) |
| 4.5 | Desbloqueo real con PIN de Windows Hello local en CLI-WIN11-02, con TPM virtual listo. [E04](../evidencies/04/README.md) |
| 4+ | PKI ejecutada en CA-ISO29, con emisión AD CS y revocación verificada con ambas CRL. Evaluación de SCT ejecutada en SRV-DC con 204 controles. WHfB empresarial N/C por los requisitos de identidad del laboratorio. [PKI](../evidencies/04/2026-12-01-pki/validacion.txt) · [Evaluación SCT](../evidencies/04/2026-12-01-sct/sct-audit.txt) |

La restauración ejecutada cubre archivos. La recuperación integral de AD DS y bare metal queda como ensayo adicional.

## Incidencias para la defensa

| Síntoma | Primera hipótesis | Prueba y corrección acotada |
|---|---|---|
| No se encuentra el dominio | DNS equivocado o SRV no publicados | Ver DNS de la NIC y consultar SRV contra .13/.22. Restaurar DNS internos correctos y forzar localizador. |
| Inicio de sesión fallido | Credencial, bloqueo, hora o canal seguro | Comparar hora, evento, estado y alcance. Distinguir login en caché, fallo de canal y fallo de autenticación. |
| GPO ausente | OU, alcance, permisos o vínculo | Ver DN de equipo/usuario y `gpresult`. Confirmar lectura, Apply y ámbito antes de corregir solo el vínculo o filtro afectado. |
| SMB incorrecto | Grupo, sesión previa o ACL | Consultar `whoami /groups`, revisar SMB y NTFS, y repetir con nueva sesión. Conservar evidencia de denegación y acceso permitido. |
| Se pierde un DC | Fallo de NIC o servicio | Ver SRV directa al otro DC, localizador, ticket nuevo y SMB. Reconectar y comprobar replicación. |
| Archivo borrado | Hay una copia anterior al borrado | Confirmar versión, recuperar hacia ruta alternativa y comparar hash y permisos antes de devolverlo. |

Guion de exposición: necesidad de la empresa → diagrama → identidad y permiso efectivo → prueba con alcance y resultado → retorno → limitaciones. Para cada resultado, indicar equipo, fecha y si corresponde a la práctica anterior, a ejecución nueva o a una prueba pendiente.
