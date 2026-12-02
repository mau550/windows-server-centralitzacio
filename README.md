# Nace un sistema · Windows Server 2025

**ISO · 1.º ASIX · CIP FP Batoi · Laboratorio individual de Alcoi**

La práctica parte de `iso29.lan`, un dominio que ya estaba en marcha. Se añadió un segundo controlador, se probaron los permisos de los departamentos y se recuperó un archivo desde una copia aislada.

| Entrega | Documentos principales | Evidencias |
|---|---|---|
| 1 · Auditoría y diseño | [Justificación](docs/01-justificacio.md) · [Auditoría](docs/01-auditoria.md) · [Diseño](docs/01-disseny-domini.md) | [E01](evidencies/01/README.md) |
| 2 · Dominio y autenticación | [Implantación de AD DS](docs/02-implantacio-ad.md) | [E02](evidencies/02/README.md) |
| 3 · Redundancia y administración | [DC02 y replicación](docs/03-dc02-replicacio.md) · [GPO, SMB y LAPS](docs/03-gpo-smb-laps.md) | [E03](evidencies/03/README.md) |
| 4 · Seguridad y recuperación | [Informe final](docs/04-informe-final.md) · [Prueba de restauración](docs/04-restauracion.md) | [E04](evidencies/04/README.md) |

- [Matriz de requisitos y defensa](docs/05-verificacio-i-defensa.md)
- [Diagrama de red y dependencias](diagramas/topologia.md)
- [Fichas técnicas y fuentes](tecnologias/README.md)
- [Scripts PowerShell y orden de ejecución](scripts/powershell/README.md)

Las pruebas del laboratorio anterior se marcan como **históricas**. Las nuevas incluyen su resultado y el enlace a la evidencia. La parada simulada de un controlador se midió en VirtualBox. La defensa en clase es individual.

**Evidencias publicadas.** Los identificadores de la cuenta administrativa y del cliente Debian se han seudonimizado.
