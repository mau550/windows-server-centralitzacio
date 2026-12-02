# Evidencias · Entrega 1

| ID | Fecha | Origen | Evidencia e interpretación |
|---|---|---|---|
| E01-01 | 22/11/2026 | Laboratorio anterior | [Edición y red](historico-version-red-dc.txt). La versión y compilación identifican Windows Server 2025 Standard Evaluation. La dirección fija identifica el punto de partida. |
| E01-02 | 22/11/2026 | Laboratorio anterior | [DNS y LDAP desde Windows 11](historico-dns-cliente.txt). A y SRV concuerdan con la IP .13. TCP 389 fue accesible. |
| E01-03 | 01/12/2026 | Anfitrión de esta sesión | [Diagnóstico del entorno](2026-12-01-diagnostico-virtualizacion.txt). Documenta el alcance de las pruebas nuevas. |
| E01-04 | 01/12/2026 | Anfitrión de esta sesión | [Copia VDI](2026-12-01-punto-retorno.txt). Se verifica la igualdad de los dos hashes SHA-256. |
| E01-05 | 01/12/2026 | VirtualBox, CLI-WIN11 | [DNS y LDAP](2026-12-01-virtualbox-dns.txt). A y SRV correctos, TCP/389 accesible y NXDOMAIN para un nombre de control. |
| E01-06 | 01/12/2026 | VirtualBox, SRV-DC y DC02 | [Consumo de Desktop Experience y Server Core](2026-12-01-virtualbox-core-desktop.txt). Tres muestras de memoria por equipo y espacio utilizado en C:. |

La comprobación invitado a invitado se realizó en la red interna `lan-iso`. Windows Server Backup generó un punto con estado del sistema y la prueba aislada recuperó un archivo. [E04](../04/README.md)
