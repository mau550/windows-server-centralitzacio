# Entrega 4 · Copia y restauración

## 1. Necesidad y resultado esperado

Recuperar un archivo de prueba y conservar una vía compatible con Microsoft para recuperar el servidor crítico y AD DS sin interferir con el dominio activo.

## 2. Tecnología, requisitos y alternativas

Windows Server Backup permite copia de estado y volúmenes críticos mediante VSS. Una copia de estado recupera componentes del sistema en un contexto compatible. Para migrar a hardware o instalación distinta se prepara BMR con volúmenes críticos. Una copia del hipervisor ayuda a conservar un laboratorio, pero se usan procedimientos compatibles con AD para restaurar DC. Una copia IFM permite preparar medios de instalación de un DC adicional. Una réplica refleja cambios, incluidos errores y borrados.

## 3. Estado anterior, decisiones y configuración

El histórico acredita un trabajo programado de copia IFM. Se propone una copia normal con Windows Server Backup en volumen dedicado excluido de la selección de origen. Se conserva una segunda copia protegida en NAS o medio independiente, con acceso limitado y test periódico. Objetivos del ejercicio: RPO máximo 24 horas con copia diaria y RTO objetivo 60 minutos para el archivo. El tiempo real se mide durante la prueba.

1. Preparar un disco separado `E:` con espacio suficiente, comprobar con `Get-Volume` y anotar capacidad. Crear `C:\PruebaRecuperacion\testigo.txt` con contenido ficticio y calcular `Get-FileHash` antes de copiar.
2. En SRV-DC, instalar `Install-WindowsFeature Windows-Server-Backup` si falta y ejecutar `wbadmin start backup -backupTarget:E: -include:C: -allCritical -systemState -vssCopy`. Revisar el mensaje final y `wbadmin get versions -backupTarget:E:`.
3. Tras cerrar el sistema de forma ordenada, preparar copia de ensayo coherente y red aislada sin puente. Para un ensayo BMR, VM destino con igual o mayor capacidad, ISO de Server 2025 y disco de copia como medio. Arrancar WinRE desde la ISO, elegir Reparar → Recuperación de imagen y seleccionar la versión fechada. Para probar recuperación de archivo sobre copia aislada puede usarse una copia arrancable coherente del servidor junto con una copia del volumen de respaldo. Comprobar desde el hipervisor que el invitado tiene NIC desconectada o LAN exclusiva sin ruta.
4. En la copia aislada, recuperar el testigo a una ruta alternativa. Usar el identificador de `wbadmin get versions`: `wbadmin start recovery -version:<identificador> -itemType:File -items:C:\PruebaRecuperacion\testigo.txt -backupTarget:E: -recoveryTarget:C:\Restaurado -overwrite:CreateCopy`. Comparar longitud, hash, permisos y contenido. Conservar solo datos ficticios en las evidencias.
5. Si se ensaya AD completo, seguir la guía de recuperación de bosque. Un BMR puede requerir restauración autoritativa de SYSVOL según el punto de recuperación y estrategia. Validar AD DS, DNS, DNS SRV, SYSVOL, NETLOGON y consulta de objeto conocido. Mantener el DC recuperado aislado durante todo el ensayo.

## 4. Pruebas, evidencias y conclusiones

Registrar fecha y hora, versión de copia, dispositivo destino, aislamiento, prueba previa de ausencia en destino, resultado de `wbadmin`, comparación de hashes y duración. Una recuperación de archivo demuestra la recuperación del objeto. La recuperación de AD requiere también verificar el directorio y SYSVOL. El estado actual figura en [E04](../evidencies/04/README.md).

En VirtualBox se usó W: porque E: correspondía a una unidad óptica. La copia de volúmenes críticos y estado del sistema tomó 288,6 s. El clon `SRV-DC-RECUP` arrancó con copias independientes de ambos VDI y todas sus NIC deshabilitadas. `wbadmin` recuperó `C:\Restaurado\testigo.txt` en 11,6 s con los mismos 65 bytes, SHA-256 y ACL. El ensayo cubre recuperación de archivos. [Copia](../evidencies/04/2026-12-01-virtualbox-windows-server-backup.txt) · [Restauración](../evidencies/04/2026-12-01-virtualbox-restauracion.txt)

## 5. Retorno, riesgos y limitaciones

Apagar la VM aislada al terminar y conservar la copia según la retención del laboratorio. No conectar simultáneamente el DC restaurado y su original a la misma LAN. Si falla la restauración, revisar versión, acceso al medio, espacio, eventos Backup/VSS y compatibilidad del destino. Conservar una copia conocida como buena antes de repetir. La carpeta de copias queda fuera de Git.

## 6. Fuentes y uso de IA

Microsoft, Windows Server 2025, consultadas el 01/12/2026. [Backup del estado](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-backing-up-system-state) · [Recuperación completa](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/forest-recovery-guide/ad-forest-recovery-perform-full-server-recovery) · [wbadmin backup](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/wbadmin-start-backup) · [wbadmin recovery](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/wbadmin-start-recovery). IA según el [README](../README.md).
