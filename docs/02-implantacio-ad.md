# Entrega 2 · Dominio y autenticación

## 1. Necesidad y resultado esperado

Cada persona inicia sesión con una identidad corporativa. Los equipos confían en el dominio y el acceso a los servicios depende de sus grupos.

## 2. Tecnología, requisitos y alternativas

| Concepto | Aplicación |
|---|---|
| Dominio | Partición administrativa con usuarios, equipos, grupos y política de cuenta común. |
| Bosque | Conjunto de dominios que comparten esquema, configuración y catálogo global. Aquí hay un solo dominio. |
| Controlador de dominio | Hospeda una réplica de AD, autentica identidades y publica servicios. |
| OU | Organiza objetos y permite delegar tareas y vincular GPO. |
| Grupo de seguridad | Agrupa identidades y puede aparecer en ACL. |
| Cuenta de equipo | Identidad propia del equipo y base de su canal seguro con el dominio. |
| DNS | Resuelve A/AAAA y SRV. El localizador usa SRV para encontrar el controlador. |
| Kerberos | El KDC incluye AS y TGS. El usuario obtiene un TGT y lo usa para solicitar un ticket de servicio para un SPN, por ejemplo `cifs/srv-dc.iso29.lan`. |
| LDAP | Protocolo para consultar o modificar el directorio. Un enlace LDAP puede autenticarse con Kerberos mediante SASL. |
| NTLM | Autenticación desafío-respuesta que puede aparecer por compatibilidad o uso de IP. Se audita antes de reducir su uso. |

La propuesta de cuenta de dominio fija mínimo 14 caracteres, historial 24, complejidad activa, almacenamiento reversible desactivado y bloqueo tras 5 intentos durante 15 minutos con ventana de 15. La configuración previa de 10 caracteres no se presenta como el nuevo resultado. El mínimo no elimina reutilización externa, contraseñas predecibles o phishing. El bloqueo reduce intentos continuos y puede facilitar denegación de servicio. Se prueba con cuenta ficticia prescindible y acceso administrativo de emergencia comprobado. MFA en accesos que lo soporten, separación de privilegios, LAPS y observación de eventos completan el control. Una política granular se aplica por usuario o grupo global, no por una OU.

## 3. Estado anterior, decisiones y configuración

El 22/11 ya existían el dominio `iso29.lan`, AD DS/DNS en `srv-dc` y la unión de `cli-win11`. Se conserva ese bosque. La instalación original dejó constancia de la IP y del cambio al DNS propio. El procedimiento histórico fue instalar el rol y ejecutar `Install-ADDSForest -DomainName iso29.lan -DomainNetbiosName ISO29 -InstallDns` tras comprobar el estado inicial. La contraseña DSRM se facilita como secreto interactivo. Si AD ya está desplegado, se empieza en la comprobación de salud y no se vuelve a crear el bosque.

1. En SRV-DC, comprobar versión, IP, DNS, zona horaria, hora, `Get-ADDomain` y `Get-ADForest`. Verificar `Get-DnsServerZone` y los SRV de LDAP y Kerberos consultando a .13.
2. Revisar la OU antigua `Informatica` y crear la estructura nueva en paralelo con [la importación CSV](../scripts/powershell/02-importar-usuarios.ps1). Las contraseñas se solicitan como SecureString y se cambian al primer inicio.
3. En el cliente nuevo, comprobar edición, IP, DNS y hora contra el DC. Unirlo desde consola elevada con `Add-Computer -DomainName iso29.lan -OUPath 'OU=Piloto,OU=Equipos,OU=Empresa,DC=iso29,DC=lan' -Credential (Get-Credential) -Restart`. Usar una cuenta delegada si está disponible y comprobar el acceso local de emergencia.
4. Capturar `Get-ADDefaultDomainPasswordPolicy` antes de cambiarla. Con un administrador alternativo verificado, aplicar la propuesta con `Set-ADDefaultDomainPasswordPolicy -Identity iso29.lan -MinPasswordLength 14 -PasswordHistoryCount 24 -ComplexityEnabled $true -ReversibleEncryptionEnabled $false -LockoutThreshold 5 -LockoutDuration (New-TimeSpan -Minutes 15) -LockoutObservationWindow (New-TimeSpan -Minutes 15)`. Verificar el valor efectivo y posibles PSO. Documentar la política del dominio en su GPO de ámbito de dominio y evitar configuraciones contradictorias.

## 4. Pruebas, evidencias y conclusiones

| Prueba | Criterio observable |
|---|---|
| DNS | SRV LDAP y Kerberos apuntan a DC accesibles. A resuelve a IP correcta. Un nombre inexistente devuelve NXDOMAIN. |
| Dos equipos | En cada equipo `PartOfDomain=True`, `Test-ComputerSecureChannel` devuelve True y `nltest /dsgetdc:iso29.lan /force` encuentra un DC. |
| Dos identidades | Iniciar sesión localmente como `ISO29\nvidal` y `ISO29\aferrer` en equipos de prueba. Registrar `whoami`, `whoami /groups`, `klist` y `klist get cifs/srv-dc.iso29.lan` desde cada sesión. |
| Contraseña y bloqueo | Probar contraseña rechazada y bloquear únicamente la cuenta ficticia desechable. Contrastar `Search-ADAccount -LockedOut`, evento 4740 y desbloqueo controlado. |
| Autorización | Una cuenta autenticada con TGT puede recibir acceso denegado en la carpeta de otro departamento. Contrastar con los permisos efectivos del recurso. |

[E02](../evidencies/02/README.md) distingue lo acreditado por el laboratorio anterior y la ejecución nueva. La unión histórica de un cliente no demuestra dos clientes ni dos inicios de sesión.

**Ampliación Debian.** Con DNS interno y hora sincronizada, instalar `realmd sssd-ad sssd-tools adcli libnss-sss libpam-sss krb5-user smbclient`. Ejecutar `realm discover iso29.lan`, `realm join -U CUENTA_DELEGADA iso29.lan`, restringir acceso con `realm deny --all` y permitir el grupo elegido con `realm permit -g 'gg-sat@iso29.lan'`. Comprobar `realm list`, `id nvidal@iso29.lan`, `kinit`, `klist` y acceso SMB con nombre DNS. Mantener cuenta local y verificar un miembro autorizado y otro denegado. En Windows, el vínculo de equipo y GPO se integran de forma nativa. En Debian, SSSD conecta identidades con PAM/NSS y el resto de gestión depende de herramientas Linux. El valor de la prueba es reutilizar identidades sin crear cuentas locales paralelas.

El 02/12/2026 se ejecutó en VirtualBox con Debian 13 en `lan-iso`. Se completó GRUB en el disco original, se instaló el metapaquete `sssd` y se unió `DEBIAN-ISO29` a `iso29.lan` con `realm join --client-software=sssd --membership-software=samba`. Se eligió Samba para inscribir el equipo tras un fallo de `adcli` al cambiar la contraseña de su cuenta. `adcli testjoin` validó después el vínculo. Nora Vidal inició una sesión local mediante PAM con el grupo `GG-SAT`, recibió un ticket CIFS y listó el recurso SAT. El servidor denegó a esa misma cuenta el acceso a Comercial. Aina Ferrer obtuvo un ticket Kerberos y la política local de Debian denegó su sesión. Los dos clientes Windows 11 usan la unión nativa y reciben directivas de equipo. En Debian, SSSD resolvió las mismas identidades y el acceso local se limitó con la política de realmd. [Registro de ejecución](../evidencies/02/2026-12-02-virtualbox-debian-dominio.txt) · [Informe técnico sobre el fallo de KPASSWD](https://lists.samba.org/archive/cifs-protocol/2024-December/004390.html)

## 5. Retorno, riesgos y limitaciones

Conservar la cuenta local del cliente y registrar DNS y OU previos. Retirar un miembro con credencial local y de dominio comprobadas, restituir su DNS original y verificar acceso por consola. Restaurar los valores previos de contraseña reunidos antes del cambio. Para altas CSV, conservar el inventario de objetos creados, desactivar primero las cuentas de prueba y retirar solo las pertenencias nuevas tras revisar dependencias. En Debian, `realm leave iso29.lan`, restaurar la resolución anterior y verificar login local.

## 6. Fuentes y uso de IA

Microsoft, Windows Server 2025 y Windows 11, consultadas el 01/12/2026. [Instalación de AD DS](https://learn.microsoft.com/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-) · [Unión al dominio](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/join-computer-to-domain) · [Kerberos](https://learn.microsoft.com/en-us/windows-server/security/kerberos/kerberos-authentication-overview). Debian 13, [realmd](https://packages.debian.org/en/trixie/realmd) y [SSSD](https://packages.debian.org/en/trixie/sssd-ad). IA según el [README](../README.md).
