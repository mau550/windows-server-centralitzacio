# Entrega 4 · Seguridad, auditoría y recuperación

## 1. Necesidad y resultado esperado

La dirección necesita proteger la infraestructura sin romper autenticación, DNS ni acceso a archivos. Cada ajuste debe tener beneficio, prueba antes/después y vuelta atrás.

## 2. Tecnología, requisitos y alternativas

Microsoft publica líneas base de configuración y ofrece Security Compliance Toolkit (SCT) para comparar y preparar directivas. CIS publica Benchmarks consensuados. Se elige el perfil DC de Windows Server 2025 para los controladores, perfil Member Server para un futuro servidor de archivos unido y perfil propio de Windows 11 coincidente con la versión para clientes. Referencias fijadas: Microsoft Windows Server 2025 v2602, Microsoft Windows 11 25H2 para un cliente actualizado y CIS Microsoft Windows Server 2025 v2.1.1 con Nivel 1 como punto de partida. Para CIS Nivel 2 se evalúan dependencias antes de aplicar controles más restrictivos. La comprobación de unos controles concretos no certifica conformidad con un benchmark completo.

Un TPM protege claves y permite vincularlas al dispositivo. Los certificados enlazan una clave pública con una identidad o servicio según una cadena de confianza. MFA combina factores, por ejemplo dispositivo y verificación mediante PIN o biometría en un mecanismo de clave. Windows Hello local permite configurar credenciales de inicio de sesión en un dispositivo. Windows Hello for Business (WHfB) registra una clave empresarial asociada a usuario y dispositivo. Un PIN Hello permanece ligado al dispositivo. El modelo elegido para estudiar es **confianza Kerberos en la nube**: tenant Microsoft Entra, identidades sincronizadas, dispositivo Entra joined o hybrid joined compatible, DC de escritura actualizados, objeto Microsoft Entra Kerberos y provisión con MFA. El modelo evita desplegar PKI para esa confianza. La prueba local de Hello no acredita WHfB ni inicio de sesión de AD con una credencial empresarial.

## 3. Estado anterior, decisiones y configuración

| Control propuesto | Riesgo de aplicar sin piloto | Decisión de prueba |
|---|---|---|
| DNS y firewall | Bloquear 53 UDP/TCP o SRV impide localizar AD y GPO. | Mantener DNS interno. Probar SRV por ambos DC. No cambiar firewall por lotes. |
| LDAP | Exigir firma o channel binding sin inventario puede romper clientes LDAP. | Auditar enlaces incompatibles y ensayar con cliente compatible antes de exigir controles. |
| SMB | Obligar firma o cifrado global rompe clientes o NAS sin soporte. | Probar firma/cifrado en recursos piloto y confirmar conexión SMB3 y ACL. |
| RDP | Restringir acceso o cambiar NLA sin consola puede bloquear administración. | Administración desde red autorizada, NLA si se utiliza RDP, comprobar consola antes del cambio. |
| NTLM y hora | Bloqueos de NTLM y gran deriva horaria pueden impedir autenticación. | Auditar primero, probar tickets Kerberos y hora, inventariar clientes de excepción. |
| Auditoría avanzada | Registro escaso pierde trazabilidad y exceso puede saturarlo. | Piloto con tamaño/retención registrados. Usar inicio de sesión, validación de credenciales, bloqueo y acceso al recurso según el escenario. |

Guardar `gpresult`, informe GPMC y copia GPO, configuración efectiva de SMB y firewall, y salida de `auditpol /get /category:*`. Separar cambios según rol. Comparar informes usando Policy Analyzer de SCT y activar solo controles seleccionados tras revisión. Documentar GPO, ámbito, responsable, resultado previsto y criterio de reversión. Se recomienda registrar eventos 4624/4625 (inicio correcto/fallido), 4740 (bloqueo), 4768/4769 (Kerberos) y 5140/5145 (SMB, con subcategorías apropiadas). Filtrar por intervalo, equipo y cuenta ficticia. Un código de resultado se interpreta junto con el contexto del intento.

## 4. Pruebas, evidencias y conclusiones

- **Flujo normal tras el piloto:** SRV y DNS en ambos DC, inicio de sesión, ticket, acceso permitido/denegado a SMB, actualización de GPO y administración remota cuando se usa.
- **Prueba negativa:** contraseña incorrecta de cuenta desechable y recurso ajeno. Contrastar dónde se registra el evento, hora, subcategoría y resultado. Guardar evidencia recortada.
- **Hello local:** en cliente compatible y mantenido, comprobar `Get-Tpm`, crear o usar una cuenta local ficticia, Configuración → Cuentas → Opciones de inicio de sesión → PIN de Windows Hello. Bloquear y desbloquear con el PIN. Conservar la contraseña por separado. Aportar evidencia del método seleccionado y sesión recuperada. La prueba se registra como realizada solo si el desbloqueo se observa.
- **Copia y restauración:** seguir [la prueba aislada](04-restauracion.md). Guardar hora, versión de copia, objeto recuperado, hash y tiempo observado.

**PKI de laboratorio.** AD CS emitió en CA-ISO29, una VM en grupo de trabajo en la red de pruebas `172.30.29.0/24`, un certificado de servidor para `servicio-pki.iso29.lan` firmado por `ISO29-LAB-ROOT`. La prueba verificó la cadena, el nombre DNS, el uso TLS de servidor y la firma de ambas listas de revocación. OpenSSL aceptó el certificado con la CRL inicial y devolvió el error 23, certificado revocado, con la CRL posterior. El ensayo cubre revocación con CRL suministradas localmente. [Emisión](../evidencies/04/2026-12-01-pki/pki-emision.txt) · [Validación](../evidencies/04/2026-12-01-pki/validacion.txt)

**Evaluación ampliada con SCT.** En SRV-DC se registraron 119 reglas de la exportación GPO y se compararon 204 controles de los perfiles *Domain Controller* y *Domain Security* de Microsoft Windows Server 2025 v2602. La comparación consultó el registro, la política de seguridad combinada exportada con `secedit`, la auditoría efectiva exportada con `auditpol` y la política de contraseñas de AD.

| Tipo de control | Coincide | Difiere | Sin valor explícito observado | Revisión manual |
|---|---:|---:|---:|---:|
| Configuración de equipo | 2 | 0 | 104 | 4 |
| Plantilla de seguridad | 28 | 13 | 23 | 0 |
| Subcategorías de auditoría | 8 | 22 | 0 | 0 |
| Total | 38 | 35 | 127 | 4 |

El mínimo de contraseña coincide en 14 caracteres. El umbral del laboratorio es de 5 fallos frente a los 3 de la referencia. La auditoría de autenticación Kerberos y de gestión de usuarios cubre éxitos, mientras la referencia incluye éxitos y fallos. Las filas sin valor explícito requieren consultar el valor predeterminado o efectivo del servicio. La evaluación registró el estado observado sin aplicar la línea base. [Transcripción](../evidencies/04/2026-12-01-sct/sct-audit.txt) · [Comparación completa](../evidencies/04/2026-12-01-sct/comparacion.csv)

El extra WHfB se registra como N/C en el laboratorio documentado, donde no consta un tenant con identidades sincronizadas y Microsoft Entra Kerberos. Como alternativa para el profesorado se propone demostrar el PIN de Hello local en un cliente aislado y explicar el flujo empresarial. Si el centro ofrece un tenant de pruebas, se puede demostrar el modelo empresarial desde un equipo híbrido y verificar un ticket Kerberos para un recurso interno. El [índice E04](../evidencies/04/README.md) reúne las evidencias de la entrega.

## 5. Retorno, riesgos y limitaciones

Para fallos tras hardening, recuperar consola, desvincular política piloto, restaurar configuración desde la copia correspondiente y volver a probar DNS, tickets, SMB, GPO e inicio de sesión. Supervisar eventos y reiniciar únicamente si el ajuste lo requiere. Probar el cambio por tipo de equipo. La disponibilidad de red, almacenamiento y anfitrión condiciona la redundancia. La copia IFM histórica acredita preparación de medios de instalación. El procedimiento de recuperación utiliza copias compatibles con AD.

## 6. Fuentes y uso de IA

Consultadas el 01/12/2026. Microsoft, [baseline Server 2025 v2602](https://techcommunity.microsoft.com/blog/microsoft-security-baselines/security-baseline-for-windows-server-2025-version-2602/4496468), [SCT y baseline 25H2](https://learn.microsoft.com/windows/security/threat-protection/windows-security-configuration-framework/security-compliance-toolkit-10) y [WHfB y confianza Kerberos en la nube](https://learn.microsoft.com/en-us/windows/security/identity-protection/hello-for-business/deploy/hybrid-cloud-kerberos-trust). CIS, [Windows Server 2025 v2.1.1](https://www.cisecurity.org/benchmark/microsoft_windows_server).

**Uso de IA.** Codex se utilizó para analizar el enunciado, consultar fuentes, redactar, preparar scripts y apoyar la verificación técnica.

## Anexo de auditoría reproducible

1. Crear un GPO de auditoría con el perfil aplicable y exportar previamente los informes. En Configuración de seguridad → Configuración de directiva de auditoría avanzada, activar Inicio de sesión (éxitos y errores), Servicio de autenticación Kerberos (éxitos y errores, en DC) y Recurso compartido de archivos según el equipo y prueba. La auditoría detallada de archivos compartidos se activa para la ventana de prueba si aporta el evento 5145 requerido.
2. En la consola apropiada, registrar estado efectivo con `auditpol /get /category:*` y guardar la marca de inicio `$inicio = Get-Date`. Hacer desde el cliente un inicio válido, un único intento de contraseña incorrecta con la cuenta desechable y las pruebas SMB. Escribir la hora y equipo de cada intento.
3. En el equipo que deba registrar cada evento, ejecutar `Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4624,4625,4740,4768,4769,5140,5145; StartTime=$inicio} | Select-Object TimeCreated,Id,MachineName`. Examinar en local los campos de los eventos coincidentes y conservar solo el extracto pertinente. En un 4625 comprobar tipo de inicio y estado. En un 4768 comprobar que coincide con el DC y la nueva solicitud.
4. Si el control impide iniciar sesión o administrar, recuperar por consola, retirar el vínculo de la GPO de piloto y comparar `auditpol` y la política efectiva con el estado registrado. Comprobar de nuevo DNS, inicio de sesión y acceso SMB.

## Balance para dirección

La réplica entre SRV-DC y DC02 permitió a CLI-WIN11-02 obtener credenciales Kerberos durante la parada de SRV-DC. El recurso SMB alojado en SRV-DC dejó de responder durante ese intervalo. Tras el retorno se verificó la replicación de objetos en ambas direcciones. [Continuidad y réplica](../evidencies/03/README.md)

Las cuentas de prueba obtuvieron tickets CIFS y recibieron los permisos previstos para escritura, lectura y denegación. Las tres GPO se aplicaron en el piloto. La copia de volúmenes críticos y estado del sistema permitió restaurar un archivo en aislamiento con su hash y ACL intactos. Windows Hello desbloqueó la cuenta local del piloto. [Administración](../evidencies/03/README.md) · [Recuperación y Hello](../evidencies/04/README.md)
