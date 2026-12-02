# Entrega 1 · Justificación

## 1. Necesidad y resultado esperado

Una única sede en Alcoi necesita altas y bajas centralizadas, permisos reproducibles por departamento y un plan de recuperación. Se conserva el laboratorio individual y se amplía progresivamente para que un cambio en el directorio, DNS o directivas tenga una comprobación y un procedimiento de retorno.

## 2. Tecnología, requisitos y alternativas

| Componente | Función y decisión |
|---|---|
| AD DS | Directorio de usuarios, grupos y equipos. Permite delegar administración y autenticar con Kerberos. |
| DNS | Resuelve nombres internos y publica los SRV de los controladores. Los miembros usan exclusivamente los DNS del dominio. |
| DHCP | Entrega IP, máscara, puerta y DNS. Se mantiene el servicio del router activo de la práctica anterior, con un único servidor DHCP en la LAN. Los DC llevan IP fija. |
| GPO | Aplica ajustes de usuario y equipo. El piloto limita el alcance y permite probar precedencia con `gpresult`. |
| SMB | Comparte archivos. Los grupos de recursos delimitan el acceso y NTFS protege las carpetas. |
| Hyper-V | Hipervisor de Microsoft. Es una alternativa para alojar máquinas virtuales con hardware compatible. Se conserva el entorno previo basado en VirtualBox. |
| Windows LAPS | Genera y rota credenciales de administrador local distintas por equipo y limita quién las recupera. |
| Administración remota | RSAT, Server Manager, PowerShell/WinRM o Windows Admin Center permiten administrar sin depender del escritorio del servidor. |
| Copias y monitorización | Windows Server Backup aporta recuperación compatible con AD. Eventos, estado de servicios, `dcdiag` y `repadmin` permiten detectar problemas. |

Standard y Datacenter incluyen AD DS, DNS, Hyper-V y gestión de archivos. Datacenter añade capacidades para infraestructuras de mayor densidad, como Storage Spaces Direct y software-defined networking. Los derechos se verifican con el contrato y el modelo aplicable. Bajo el licenciamiento completo por núcleos físicos, Standard concede típicamente dos entornos Windows Server y Datacenter virtualización ilimitada en el servidor licenciado, con las condiciones del contrato. Una instalación Evaluation aporta datos de edición y canal de evaluación. Los derechos del anfitrión y las CAL, si corresponden, se verifican por separado.

## 3. Estado anterior, decisiones y configuración

Se conserva Windows Server 2025 Standard Evaluation con Desktop Experience en `srv-dc`. En el diseño se denomina **DC01** a su función y se mantiene el nombre DNS registrado para evitar renombrar un controlador existente. Se elige Standard evaluación y Server Core para la segunda VM, con 2 vCPU, 4 GiB y 64 GiB dinámicos. Desktop Experience facilita Server Manager y las primeras comprobaciones. Core reduce los componentes instalados y permite gestionar con PowerShell y RSAT. Se asigna la misma RAM inicial a ambos para comparar sin introducir otra variable.

Recursos planificados para dos DC y dos clientes de 4 GiB cada uno: 16 GiB de invitados, 8 vCPU asignadas y 242 GiB de capacidad virtual máxima (50 + 64 + 64 + 64). Se reserva espacio aparte para copias. Son estimaciones de laboratorio. Conviene medir memoria en reposo y durante replicación y vigilar CPU y E/S antes de aumentar las VMs simultáneas. El mínimo del fabricante es un umbral de instalación, con requisitos adicionales según uso y virtualización.

## 4. Pruebas, evidencias y conclusiones

La edición y compilación históricas se acreditan en [E01](../evidencies/01/README.md). Las pruebas de conectividad y DNS están en la [auditoría](01-auditoria.md). Se considera válida la comparación de consumo cuando las VMs tienen versión, carga y memoria asignada comparables y se indica el hipervisor. Las asignaciones de memoria son una estimación, pendiente de esa medición.

## 5. Retorno, riesgos y limitaciones

El punto de retorno inicial y el acceso por consola están descritos en la auditoría. Un cambio de edición, de licencia o de modalidad se planifica como una migración independiente. No se convierte la copia del laboratorio en producción.

## 6. Fuentes y uso de IA

Microsoft, Windows Server 2025, consultado el 01/12/2026. [Comparación de ediciones](https://learn.microsoft.com/en-us/windows-server/get-started/editions-comparison?view=windows-server-2025) · [Licenciamiento](https://www.microsoft.com/en-us/licensing/product-licensing/windows-server) · [Requisitos de hardware](https://learn.microsoft.com/en-us/windows-server/get-started/hardware-requirements). IA según el [README](../README.md).
