# Entrega 3 · DC02, replicación y continuidad

## 1. Necesidad y resultado esperado

El fallo reversible de un controlador debe permitir que un cliente siga descubriendo un DC y obtenga autenticación de dominio. El objetivo cubre AD DS y DNS. SMB sigue ligado a la VM que aloja los archivos.

## 2. Tecnología, requisitos y alternativas

Un servidor miembro tiene una cuenta de equipo, pero no una réplica de AD DS. El segundo DC de escritura replica cambios del dominio, configuración, esquema y particiones DNS correspondientes. El RODC mantiene réplicas de directorio de solo lectura y limita el caché de credenciales. Resulta más apropiado para una ubicación con menor seguridad física. El catálogo global localiza objetos en el bosque y contiene una réplica parcial de otros dominios. SYSVOL se replica aparte mediante DFS Replication. Los cinco FSMO son maestro de esquema y nomenclatura, de bosque, y PDC Emulator, RID e infraestructura, de dominio. Se identifican con `netdom query fsmo`. Una interrupción breve no requiere confiscar roles.

| Herramienta | Uso y requisitos |
|---|---|
| Server Manager | Consola gráfica con inventario y gestión de roles. Requiere conectividad y administración remota habilitada. |
| RSAT | Módulos y consolas AD, DNS y GPMC desde un cliente compatible. Instalar capacidades correspondientes y usar cuenta con delegación. |
| Windows Admin Center | Puerta de enlace de administración web. Requiere instalación, certificados de confianza y conectividad hacia el servidor administrado. |
| PowerShell / WinRM | Ejecución remota y automatización. Configurar WinRM si es necesario, firewall de administración y permisos. Dentro del dominio, usar FQDN y Kerberos. Evitar TrustedHosts con comodines. |

## 3. Estado anterior, decisiones y configuración

El único DC documentado al inicio es SRV-DC (.13). La nueva VM DC02 se crea desde la ISO de evaluación oficial de Windows Server 2025, edición Standard Core, con 2 vCPU, 4 GiB, disco dinámico de 64 GiB y UEFI. Verificar `DISM /Online /Get-CurrentEdition`, `Get-ComputerInfo`, compilación, actualizaciones, nombre y hora. Usar SConfig y consola inicial, probar PowerShell remoto con una cuenta autorizada desde un cliente de administración y conservar la consola de emergencia.

1. Validar .22 como reserva y configurar 192.168.29.22/24, puerta .1 si el router está presente y DNS .13. Consultar SRV, sincronizar hora y comprobar la red.
2. Unir DC02 con `Add-Computer -DomainName iso29.lan -Credential (Get-Credential) -Restart`. Instalar `Install-WindowsFeature AD-Domain-Services -IncludeManagementTools`. Promocionar con `Install-ADDSDomainController -DomainName iso29.lan -InstallDns -ReplicationSourceDC srv-dc.iso29.lan -Credential (Get-Credential)`. Proporcionar DSRM por prompt. Antes de promover, guardar red, salud, copia del DC inicial y credenciales de consola.
3. Tras reiniciar, comprobar GC, DNS, registros y recursos SYSVOL/NETLOGON. Con replicación sana, configurar DNS cruzado con propio alternativo y poner .13/.22 en los clientes. Confirmar que no reciben resolutores públicos por DHCP. El PDC tiene una fuente horaria fiable cuando disponible. Los miembros usan la jerarquía del dominio tras unirse.
4. El [script de DC02](../scripts/powershell/03-preparar-dc02.ps1) permite repetir los pasos desde la VM nueva. Validar primero con `-Accion Diagnostico` y comprobar el alcance de red con `-Accion ConfigurarRed -Interfaz Ethernet -WhatIf`, adaptando el alias real. Ejecutar `Unir` y `Promover` en etapas separadas tras sus comprobaciones. Registrar el resultado de la [comprobación de DC](../scripts/powershell/03-verificar-dc.ps1).

## 4. Pruebas, evidencias y conclusiones

1. Ejecutar `repadmin /replsummary`, `repadmin /showrepl`, `dcdiag /e /test:DNS`, `dcdiag /e /test:Advertising`, `w32tm /monitor` y resolver LDAP/Kerberos contra .13 y .22. El criterio es cero fallos de replicación y resultados coherentes con la topología. En una red aislada registrar por separado la limitación de los reenviadores externos.
2. Crear un grupo desechable único con `New-ADGroup -GroupScope Global -Name REP-D1-PRUEBA -Server srv-dc.iso29.lan`. Consultarlo desde DC02 con `Get-ADGroup REP-D1-PRUEBA -Server dc02.iso29.lan` y comparar el ObjectGUID. Repetir con `REP-D2-PRUEBA` en sentido inverso. Anotar la hora de creación y de primera lectura en el otro controlador.
3. Con las consolas accesibles y la replicación sana, desconectar la NIC virtual de SRV-DC. Desde el cliente, limpiar caché DNS, forzar localizador con `nltest /dsgetdc:iso29.lan /force`, consultar SRV en .22 y obtener un ticket nuevo en una sesión de prueba para `ldap/dc02.iso29.lan`. Una cuenta sin primer inicio previo en ese cliente ayuda a descartar credenciales en caché. Correlacionar el evento 4768 de DC02 si la auditoría está activa.
4. Verificar que la ruta SMB de SRV-DC deja de responder mientras su NIC está desconectada. Comprobar qué operaciones ordinarias de AD continúan y anotar el efecto de los FSMO o dependencias del NAS/router. Reconectar, verificar servicios y repetir replicación. Registrar duración y resultado en [E03](../evidencies/03/README.md).

En VirtualBox, DC02 arrancó desde la imagen Core de la ISO y usó .22/24 en `lan-iso`, sin gateway activo durante el ensayo. Se inventariaron los parches de la imagen. Durante el arranque inicial, el destino no resolvía a su socio por el alias GUID de NTDS. Se volvió a registrar DNS y se sincronizaron las cinco particiones usando el CNAME de DC02. El evento DFSR 4604 confirmó la sincronización inicial de SYSVOL. [Diagnóstico de Microsoft para el error 8524](https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/replication-error-8524) · [Salida de réplica](../evidencies/03/2026-12-01-virtualbox-repadmin.txt)

La interrupción medida aprovechó la parada ordenada de SRV-DC para clonar sus discos. CLI-WIN11-02 localizó DC02 en .22 y obtuvo un TGT y un TGS LDAP nuevos. TCP/445 de SRV-DC quedó inaccesible. Al arrancar SRV-DC se volvió a comprobar la réplica y se crearon grupos de prueba en ambos sentidos. Cada destino recibió el mismo ObjectGUID que el origen, en 14,3 s y 10,1 s. [Continuidad](../evidencies/03/2026-12-01-virtualbox-continuidad.txt) · [Verificación final](../evidencies/03/2026-12-01-virtualbox-verificacion-dc.txt)

## 5. Retorno, riesgos y limitaciones

Ante fallo durante el ejercicio se reconecta la NIC primero. Se comprueba consola, DNS, hora, red y replicación antes de tocar FSMO. Se guardan DNS de cliente y ambos DC, GPO y ACL. Para retirar DC02, usar despromoción normal, revisar dependencias, registros DNS, miembros y metadatos. No se elimina manualmente la VM como sustituto de la despromoción. Core es ampliación solo cuando la administración remota se demuestra. La consola se reserva para instalación y emergencia.

## 6. Fuentes y uso de IA

Microsoft, Windows Server 2025, consultadas el 01/12/2026. [Instalación de AD DS](https://learn.microsoft.com/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-) · [DC adicionales y FSMO](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/deploy/upgrade-domain-controllers) · [DCDiag](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/dcdiag). IA según el [README](../README.md).
