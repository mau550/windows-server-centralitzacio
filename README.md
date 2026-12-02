# Nace un sistema · Windows Server 2025

**ISO · 1.º ASIX · CIP FP Batoi · Laboratorio individual de Alcoi**

El proyecto amplía el laboratorio `iso29.lan` para centralizar identidades, permisos, directivas y recuperación de una empresa ficticia con cinco departamentos.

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

**Estados.** Histórico indica una prueba fechada del laboratorio de partida. Ejecutado indica una prueba nueva respaldada por su resultado. Simulado indica una interrupción deliberada en VMs, con medición real. Pendiente identifica pruebas sin resultado. N/C requiere justificar la limitación y acordar la alternativa con el profesorado.

**Uso de IA.** Codex intervino en el análisis del enunciado, la investigación en fuentes oficiales, la redacción, la preparación de scripts y la comprobación técnica desde el entorno disponible. Las evidencias de la actividad anterior se atribuyen a ese laboratorio. La demostración y la defensa exigidas en clase son individuales.

**Evidencias publicadas.** Los identificadores de la cuenta administrativa y del cliente Debian se han seudonimizado.
