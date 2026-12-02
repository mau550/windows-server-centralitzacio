# Evidencias · Entrega 4

| ID | Prueba | Estado e interpretación |
|---|---|---|
| E04-01 | Copia IFM al NAS | [Histórico del 22/11/2026](historico-copia-ifm.txt). El código 0 y el mensaje de subida acreditan el resultado registrado de esa tarea. |
| E04-02 | Windows Server Backup de volúmenes críticos y estado del sistema | Ejecutado en SRV-DC. La versión `12/01/2026-12:13` del volumen W: admite archivos, estado del sistema y recuperación bare metal. [Salida de wbadmin](2026-12-01-virtualbox-windows-server-backup.txt) |
| E04-03 | Restauración real en aislamiento | Ejecutado. Se recuperó `testigo.txt` en la VM sin NIC en 11,6 s. Coincidieron los 65 bytes, el SHA-256 y la ACL. [Registro de recuperación](2026-12-01-virtualbox-restauracion.txt) |
| E04-04 | Hardening anterior/posterior y eventos correlacionados | Ejecutado para auditoría de cuentas. Se registró el estado previo, se probó el evento 4740 y se restauró la auditoría inicial. [Registro](2026-12-01-virtualbox-auditoria-bloqueo.txt) |
| E04-05 | Desbloqueo con Windows Hello local o WHfB | Ejecutado con la cuenta local de CLI-WIN11-02 y TPM virtual listo. [PIN configurado](2026-12-01-hello-pin-configurado.png) · [Petición de PIN](2026-12-01-hello-peticion-pin.png) · [Sesión recuperada](2026-12-01-hello-desbloqueado.png) |
| E04-06 | Emisión y revocación con AD CS | CA-ISO29 emitió el certificado el 01/12/2026. La validación reproducida el 02/12 aceptó la cadena con la CRL inicial y detectó el certificado revocado con la CRL posterior. [Emisión](2026-12-01-pki/pki-emision.txt) · [Comandos y resultados](2026-12-01-pki/validacion.txt) · [Raíz](2026-12-01-pki/raiz.cer) · [Certificado de servidor](2026-12-01-pki/servidor.cer) · [CRL inicial](2026-12-01-pki/antes.crl) · [CRL posterior](2026-12-01-pki/despues.crl) |
| E04-07 | Evaluación ampliada con Security Compliance Toolkit | Ejecutada en SRV-DC el 01/12/2026. De 204 controles, 38 coinciden, 35 difieren, 127 carecen de valor explícito observado y 4 requieren revisión manual. [Transcripción](2026-12-01-sct/sct-audit.txt) · [Comparación por control](2026-12-01-sct/comparacion.csv) · [Script de la ejecución](2026-12-01-sct/sct-audit.ps1) |

Formato de registro cuando se ejecute una prueba: fecha ISO 8601, máquina y rol, contexto y ámbito, comando, resultado esperado, resultado observado y conclusión. Añadir incidencias y retorno aplicado, si procede.
