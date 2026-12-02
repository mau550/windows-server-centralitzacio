# Ejecución de scripts

Usar Windows PowerShell 5.1 en el invitado correspondiente. Para las órdenes de administración, abrir consola elevada y usar la cuenta autorizada. Guardar la salida original fuera del repositorio y revisar datos, rutas, nombres y secretos antes de publicar un extracto.

| Script | Uso |
|---|---|
| `01-auditoria.ps1` | Inventario y DNS. Ejecutarlo en DC01 y en cada Windows 11 para registrar resultados comparables. |
| `02-importar-usuarios.ps1` | Importación de cuentas ficticias, OU y grupos en `iso29.lan`. Ejecutar primero con `-WhatIf`, revisar altas y después ejecutar en DC01. Requiere módulo ActiveDirectory. Las contraseñas temporales se piden como entrada oculta. |
| `03-preparar-dc02.ps1` | Diagnostica la VM nueva y automatiza los pasos separados de red, unión y promoción. Antes de configurar, comprobar la reserva de IP y guardar el estado previo. Antes de promover, verificar copia, hora, acceso de emergencia y salud de DC01. |
| `03-verificar-dc.ps1` | Comprobaciones de los DC y DNS. Requiere herramientas AD, DNS accesible y privilegios suficientes para DCDiag. |

Ejemplo de captura desde una consola administrativa tras preparar una carpeta privada.

```powershell
.\01-auditoria.ps1 *>&1 | Tee-Object -FilePath 'C:\Temp\01-auditoria.txt'
.\02-importar-usuarios.ps1 -WhatIf
.\03-verificar-dc.ps1 *>&1 | Tee-Object -FilePath 'C:\Temp\03-salud-dc.txt'
```

La importación conserva las cuentas existentes de la OU esperada y agrega las pertenencias previstas. Revisar colisiones, pertenencias preexistentes y cuentas parcialmente creadas ante un fallo. Al capturar una prueba de LAPS se usan solo metadatos de estado, sin mostrar contraseñas.
