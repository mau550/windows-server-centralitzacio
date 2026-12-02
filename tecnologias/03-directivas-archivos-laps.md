# Directivas, archivos y credenciales locales

**Necesidad.** Repetir ajustes en clientes y aplicar mínimo privilegio a archivos y cuentas locales.

**Tecnología, requisitos y alternativas.** Una GPO delimita la aplicación por vínculo, OU y filtrado. SMB publica recursos, NTFS protege objetos. Los grupos locales de dominio representan acceso a recursos. Windows LAPS guarda un secreto por equipo en AD con cifrado y delegación. Para rotación automática se verifica la edición y actualización del cliente.

**Estado y configuración.** La GPO de pantalla previa se conserva. Se crean objetos de piloto aparte y se usan grupos departamentales en los recursos. LAPS se limita al piloto y al principal de recuperación designado.

**Pruebas.** `gpresult` en piloto y control, lectura/escritura y denegación SMB, metadatos de LAPS con una cuenta delegada y otra sin acceso. En ambos accesos se evita mostrar contraseñas. Configuración y estado en la [entrega 3](../docs/03-gpo-smb-laps.md).

**Retorno.** Copia de GPO y ACL, desvinculación, restauración de permisos y comprobación de cuenta de emergencia antes de retirar cambios de LAPS.

**Fuentes.** Microsoft Windows Server 2025 y Windows 11, consultadas el 01/12/2026. [Group Policy](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/group-policy/group-policy-overview) · [SMB](https://learn.microsoft.com/en-us/windows-server/storage/file-server/file-server-smb-overview) · [Windows LAPS](https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-overview). IA según el [README](../README.md).
