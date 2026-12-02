# Seguridad y recuperación

**Necesidad.** Limitar riesgo, disponer de registro de actividad y recuperar datos con tiempo medido.

**Tecnología, requisitos y alternativas.** Las baselines describen ajustes recomendados por versión y rol, y Policy Analyzer ayuda a comparar. TPM protege claves. Hello local permite autenticación en el equipo y WHfB incorpora el modelo de identidad empresarial. VSS y Windows Server Backup permiten copias compatibles con los componentes de AD. Una réplica ayuda a mantener servicio durante una caída.

**Estado y configuración.** Existe copia IFM histórica. Se plantea backup de volúmenes críticos y estado, más recuperación en aislamiento. El hardening se limita a controles seleccionados y un piloto. Para la vía actual se propone Hello local con TPM compatible.

**Pruebas.** Correlación de eventos, SRV, SMB, bloqueo, acceso administrativo, versión de copia y verificación de archivo restaurado por hash. Véanse el [informe](../docs/04-informe-final.md) y [recuperación](../docs/04-restauracion.md).

**Retorno.** Volver al ámbito piloto y a las políticas respaldadas. Apagar la VM recuperada y dejarla aislada. Revisar la integridad y permisos de las copias.

**Fuentes.** Consultadas el 01/12/2026. [Microsoft SCT](https://learn.microsoft.com/windows/security/threat-protection/windows-security-configuration-framework/security-compliance-toolkit-10) · [CIS Windows Server 2025](https://www.cisecurity.org/benchmark/microsoft_windows_server) · [Guía Microsoft de recuperación del bosque](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/ad-forest-recovery-guide/ad-forest-recovery-procedures). IA según el [README](../README.md).
