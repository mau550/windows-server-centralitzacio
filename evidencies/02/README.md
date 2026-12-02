# Evidencias · Entrega 2

| ID | Fecha | Origen | Evidencia e interpretación |
|---|---|---|---|
| E02-01 | 22/11/2026 | Laboratorio anterior | [AD y DNS](historico-ad-dns.txt). Se observa el primer DC, registros internos y diagnósticos básicos sanos en la fecha del registro. |
| E02-02 | 22/11/2026 | Laboratorio anterior | [Primer Windows 11](historico-cliente-dominio.txt). Pertenencia y canal seguro correctos. |
| E02-03 | 22/11/2026 | Laboratorio anterior | [OU y política previa](historico-organizacion-politica.txt). La quinta OU era Informática. La ampliación crea SAT y revisa migración. |
| E02-04 | 22/11/2026 | Laboratorio anterior | [Captura de Server Manager](historico-server-manager.png). El tablero muestra AD DS y DNS en el único servidor del laboratorio. |
| E02-05 | 01/12/2026 | VirtualBox, SRV-DC | [Salud de AD y DNS](2026-12-01-virtualbox-salud-ad.txt). DCDiag superó las pruebas de conectividad, publicación, SYSVOL, NETLOGON y servicios. |
| E02-06 | 01/12/2026 | VirtualBox, SRV-DC | [Importación CSV](2026-12-01-virtualbox-importacion.txt). Ensayo `-WhatIf`, altas reales y verificación de cuenta y grupo para las cinco filas. |
| E02-07 | 01/12/2026 | VirtualBox, CLI-WIN11-02 | [Unión del segundo cliente](2026-12-01-cli02-virtualbox-union.png). Windows 11 Pro se incorporó a la OU Piloto y se verificó el canal seguro tras reiniciar. |
| E02-08 | 01/12/2026 | VirtualBox, SRV-DC | [Directiva de cuenta y bloqueo](2026-12-01-virtualbox-politica-cuentas.txt). Mínimo de 14 caracteres y bloqueo de prueba al quinto fallo contabilizado por AD. [Evento 4740](../04/2026-12-01-virtualbox-auditoria-bloqueo.txt) |
| E02-09 | 01/12/2026 | VirtualBox, CLI-WIN11-02 | [Sesiones Kerberos](../03/2026-12-01-virtualbox-kerberos-smb.txt). Comercial y SAT obtuvieron tickets CIFS con resultados de autorización distintos. |
| E02-10 | 01/12/2026 | VirtualBox, CLI-WIN11 | [Canal de Netlogon](../03/2026-12-01-virtualbox-gpo-control.txt). El cliente original sigue unido y obtiene código 0 en `nltest /sc_query`. |
| E02-11 | 01/12/2026 | VirtualBox, CLI-LINUX | [Incidencia de GRUB](2026-12-01-virtualbox-debian-grub.txt). `grub-pc` quedó a medio configurar y se interrumpió ese intento de unión. |
| E02-12 | 02/12/2026 | QEMU, copia aislada de CLI-LINUX | [Reparación de GRUB](2026-12-02-qemu-debian-grub.txt). Se reinstaló el cargador en el disco de la copia, `grub-pc` quedó configurado y `dpkg --audit` no registró incidencias. En el [reinicio desde el disco](2026-12-02-qemu-debian-reinicio.png) el sistema cargó el kernel y reconoció la partición raíz. |
| E02-13 | 02/12/2026 | VirtualBox, CLI-LINUX y SRV-DC | [Integración de Debian](2026-12-02-virtualbox-debian-dominio.txt). Unión verificada, autenticación Kerberos de ambas cuentas, sesión local permitida solo a SAT y acceso SMB de la cuenta SAT permitido en su carpeta y denegado en Comercial. |

Las sesiones de Windows se probaron mediante VirtualBox Guest Control. En Debian se comprobó PAM desde la cuenta local `adminlab`.

## Punto de retorno de Debian

Se tomó la instantánea `iso29-antes-de-unir-debian` antes de reparar el cargador y registrar la máquina en el dominio. Para deshacer la integración, retirar primero la pertenencia al dominio según el [procedimiento de retorno](../../docs/02-implantacio-ad.md#5-retorno-riesgos-y-limitaciones) y comprobar el acceso de la cuenta local. Recuperar la instantánea solo si hace falta volver al estado anterior del disco.
