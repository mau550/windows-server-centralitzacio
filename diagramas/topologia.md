# Topología del laboratorio

La LAN existente es `lan-iso`, `192.168.29.0/24`. Las direcciones .22 y .23 corresponden al diseño de ampliación. El ensayo QEMU usa una LAN interna independiente y conserva las IP de los invitados.

```mermaid
flowchart TB
    R["Router .1 · DHCP y salida de la LAN"]
    L["Sede Alcoi · 192.168.29.0/24"]
    D1["SRV-DC .13 · DC01 · AD DS, DNS, GC y SMB"]
    D2["DC02 .22 · AD DS, DNS y GC"]
    N["NAS .10 · copias"]
    C1["CLI-WIN11 .17"]
    C2["CLI-WIN11-02 .23"]
    DEB["Debian .16 · ampliación"]
    R --- L
    L --- D1 & D2 & N & C1 & C2 & DEB
    D1 <-->|"AD, DNS integrado y SYSVOL"| D2
    D1 -->|"copia protegida"| N
```
