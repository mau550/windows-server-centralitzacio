# Entrega 3 · GPO, archivos y credenciales locales

## 1. Qué se prueba primero en el piloto

CLI-WIN11-02 fue el equipo piloto para el bloqueo por inactividad, el firewall y LAPS. CLI-WIN11 quedó fuera de esa OU para comparar qué directivas recibía cada equipo.

## 2. Alcance de las directivas y los permisos

La GPO se vincula a sitio, dominio u OU. La precedencia ordinaria sigue local, sitio, dominio y OU. También cuentan orden de vínculo, herencia bloqueada, vínculos forzados, acceso de lectura/aplicación, filtros WMI y separación de usuario/equipo. La ubicación del objeto importa. Las tres políticas de equipo se prueban primero en `OU=Piloto`, con otro cliente fuera como control. Los permisos SMB determinan quién entra por red y los NTFS lo que puede hacer en cada ruta. En acceso por red se cumplen ambas capas. En la consola local solo interviene NTFS.

Windows LAPS cambia credenciales locales para que no se reutilicen entre equipos. La escritura la hace la cuenta de equipo, y se restringen lectura y descifrado por separado. En AD, el cifrado requiere un nivel funcional mínimo de 2016. El esquema se amplía una sola vez. En Server 2025 se usa Windows LAPS integrado. Se verifica compatibilidad y actualizaciones del cliente antes de aplicar.

## 3. Configuración de GPO, SMB y LAPS

Ya existía una GPO de usuario para bloquear la pantalla. En el piloto se aplicaron estas tres directivas de equipo.

| GPO | Ajuste y ámbito |
|---|---|
| `PILOTO-Inactividad` | Inicio de sesión interactivo, límite de inactividad del equipo, 600 segundos. |
| `PILOTO-Firewall` | Activar Windows Defender Firewall en el perfil Dominio, conservando las reglas y verificando los flujos autorizados. |
| `PILOTO-LAPS` | Copia en AD, cifrado, principal `ISO29\GG-LAPS-Recuperacion`, longitud 20, complejidad 4, rotación 14 días. |

Exportar el estado inicial con `Backup-GPO -All -Path <carpeta-privada>` y guardar el alcance y filtrado. Crear las GPO en GPMC y vincularlas a `OU=Piloto,OU=Equipos,OU=Empresa,DC=iso29,DC=lan`. En el piloto de inactividad usar Configuración del equipo → Directivas → Configuración de Windows → Configuración de seguridad → Directivas locales → Opciones de seguridad. En el piloto de firewall usar Configuración de seguridad → Firewall de Windows Defender con seguridad avanzada → Propiedades → Perfil de dominio. Dejar habilitados los permisos de lectura y aplicación para los equipos del piloto. Comprobar consola antes de modificar el firewall. Crear un grupo global de recuperación con cuenta de soporte delegada. En el piloto instalar o verificar una cuenta administradora local dedicada `AdminSoporte` activa y registrar el acceso de emergencia. En GPMC, ruta Configuración del equipo → Directivas → Plantillas administrativas → Sistema → LAPS. Si hay almacén central, comprobar que el ADMX y el ADML de LAPS estén en él. Configurar el nombre de la cuenta administrada como `AdminSoporte`.

En el dominio, revisar privilegios, ejecutar `Update-LapsADSchema`, comprobar `Find-LapsADExtendedRights -Identity <DN de Piloto>`, conceder escritura propia con `Set-LapsADComputerSelfPermission -Identity <DN de Piloto>` y lectura con `Set-LapsADReadPasswordPermission -Identity <DN de Piloto> -AllowedPrincipals 'ISO29\GG-LAPS-Recuperacion'`. Revisar titulares de permisos extendidos. La ampliación del esquema requiere respaldo y revisión previa, porque desvincular la GPO no elimina los atributos de esquema.

Para SMB, crear un recurso por departamento. En la capa SMB conceder Change a `DL-SMB-<Depto>-RW`, Read a `DL-SMB-<Depto>-RO` y Full a administradores del servidor. En NTFS, conceder Modify, ReadAndExecute y FullControl respectivamente. Conservar SYSTEM y administradores y revisar herencia. No se asigna acceso amplio a `Everyone`. Preferir grupo sin permiso frente a denegación explícita, salvo requisito. Habilitar cifrado en los recursos de prueba si todos los clientes lo soportan. Los grupos globales departamentales se anidan en el grupo RW de su departamento. Usar cuentas sin privilegios para verificar.

## 4. Resultados en el piloto y el equipo de control

| Prueba | Resultado esperado y evidencia |
|---|---|
| GPO | `gpupdate /force` y `gpresult /h C:\Temp\rsop.html` desde contexto elevado. Las tres aparecen en el piloto. La cuenta y equipo fuera del ámbito muestran que esas GPO no se aplican. Verificar que la sesión bloquea y registrar `Get-NetFirewallProfile -PolicyStore ActiveStore -Name Domain` junto con las pruebas DNS y SMB. |
| SMB RW | `aferrer` accede a `\\srv-dc.iso29.lan\Comercial` y crea, edita y borra un archivo de prueba. Registrar ACL, permisos SMB y sesión. |
| SMB RO y denegado | Un usuario asignado al grupo RO lee y recibe denegación al escribir. `nvidal` recibe denegación en Comercial si solo tiene SAT. Cerrar sesión y renovar token después de cada cambio de grupo. |
| LAPS delegado | Usar `Get-LapsADPassword -Identity CLI-WIN11-02` pasando la salida directamente a `Select-Object ComputerName,Account,PasswordUpdateTime,ExpirationTimestamp,DecryptionStatus`. La cuenta autorizada obtiene estado correcto y la cuenta normal carece de acceso útil. No incluir vistas con el valor devuelto. |
| LAPS rotación | Ejecutar `Reset-LapsPassword` desde consola administrativa del piloto y comparar marcas temporales tras replicación. Comprobar el registro `Microsoft-Windows-LAPS/Operational` y la función de la cuenta de emergencia. |

`gpresult` mostró las tres directivas en CLI-WIN11-02 y se observó el bloqueo por inactividad. En CLI-WIN11 no aparecieron los ajustes piloto de inactividad y LAPS. [Prueba del piloto](../evidencies/03/2026-12-01-virtualbox-gpo-piloto.txt) · [Equipo de control](../evidencies/03/2026-12-01-virtualbox-gpo-control.txt)

## 5. Retorno, riesgos y limitaciones

Guardar vínculos y filtrado, respaldar GPO, exportar `Get-SmbShareAccess` y guardar ACL NTFS con `icacls /save` en ubicación privada. Desvincular primero la GPO del piloto y revertir de forma explícita los ajustes que persistan. Si un recurso se revierte, recuperar las ACL en la ruta correspondiente y recrear los permisos SMB anteriores. Ante un fallo de LAPS mantener la consola abierta, verificar la credencial recuperable y retirar delegaciones sobrantes solo tras probar la vuelta atrás. La contraseña actual seguirá vigente hasta otra rotación o cambio controlado. Desvincular LAPS deja de aplicar la política. Un DC con SMB añade exposición, aceptada aquí por dimensionamiento de laboratorio.

## 6. Fuentes

Microsoft, Windows Server 2025 y Windows 11, consultadas el 01/12/2026. [Windows LAPS con AD](https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-scenarios-windows-server-active-directory) · [Ajustes de LAPS](https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-management-policy-settings) · [SMB y características](https://learn.microsoft.com/en-us/windows-server/storage/file-server/smb-feature-descriptions) · [gpresult](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/gpresult).

## Anexo reproducible de permisos SMB

Ejemplo para Comercial, desde SRV-DC. Confirmar que el recurso y la carpeta son nuevos. Para un recurso existente, seguir el respaldo y revisión de ACL de la sección 5. La identidad de administradores se resuelve por SID para que la orden funcione con la interfaz en español o inglés.

```powershell
$groupPath = 'OU=Grupos,OU=Empresa,DC=iso29,DC=lan'
$rw = 'DL-SMB-Comercial-RW'
$ro = 'DL-SMB-Comercial-RO'
$path = 'C:\Departamentos\Comercial'
if ((Test-Path -LiteralPath $path) -or (Get-SmbShare -Name Comercial -ErrorAction SilentlyContinue)) {
    throw 'La ruta o el recurso existen. Revisar la configuración previa.'
}
foreach ($group in @($rw, $ro)) {
    if (-not (Get-ADGroup -Filter "SamAccountName -eq '$group'")) {
        New-ADGroup -Name $group -SamAccountName $group -Path $groupPath -GroupScope DomainLocal -GroupCategory Security
    }
    $existing = Get-ADGroup -Identity $group
    if ($existing.GroupScope -ne 'DomainLocal' -or $existing.GroupCategory -ne 'Security' -or
        $existing.DistinguishedName -ne "CN=$group,$groupPath") {
        throw "Grupo incompatible: $group"
    }
}
Add-ADGroupMember -Identity $rw -Members 'GG-Comercial'
New-Item -ItemType Directory -Path $path -ErrorAction Stop | Out-Null
$rwSid = (Get-ADGroup $rw).SID.Value
$roSid = (Get-ADGroup $ro).SID.Value
icacls.exe $path /grant:r '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F' "*${rwSid}:(OI)(CI)M" "*${roSid}:(OI)(CI)RX"
if ($LASTEXITCODE -ne 0) { throw 'No se pudieron aplicar permisos NTFS.' }
icacls.exe $path /inheritance:r
if ($LASTEXITCODE -ne 0) { throw 'No se pudo retirar la herencia NTFS.' }
$adminSid = [System.Security.Principal.SecurityIdentifier]::new('S-1-5-32-544')
$admins = $adminSid.Translate([System.Security.Principal.NTAccount]).Value
New-SmbShare -Name Comercial -Path $path -FullAccess $admins -ChangeAccess "ISO29\$rw" -ReadAccess "ISO29\$ro" -EncryptData $true
Get-SmbShareAccess -Name Comercial
(Get-Acl -LiteralPath $path).Access
```

Repetir con Dirección, Administración, Producción y SAT usando sus nombres sin tildes en los identificadores. Asignar un perfil ficticio de solo lectura al grupo RO para la prueba. No dar acceso a ese mismo perfil a través de RW.
