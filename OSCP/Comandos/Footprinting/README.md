# Footprinting — Enumeración por servicio (a fondo)

> Chuletas detalladas de **enumeración/footprinting** para el OSCP, una por servicio.
> Filosofía: **enumerar es el 80% del trabajo**. No buscas "el exploit", construyes una foto completa de la máquina hasta que un detalle (una versión, un share, un usuario, una mala configuración) te da la vía de entrada.
> Variables: `$IP`, `$RANGE`, `$DOMAIN`, `$LHOST`. Guarda salidas en `scans/` y toda credencial/usuario en `loot/creds.txt`.

## Índice

| Servicio | Puertos | Página |
|----------|---------|--------|
| Recon de dominio / OSINT | — | [Dominio-OSINT.md](Dominio-OSINT.md) |
| FTP | 21 | [FTP.md](FTP.md) |
| SMB / RPC | 139, 445 | [SMB.md](SMB.md) |
| NFS | 111, 2049 | [NFS.md](NFS.md) |
| DNS | 53 | [DNS.md](DNS.md) |
| SMTP | 25, 465, 587 | [SMTP.md](SMTP.md) |
| IMAP / POP3 | 110, 143, 993, 995 | [IMAP-POP3.md](IMAP-POP3.md) |
| SNMP | 161, 162/udp | [SNMP.md](SNMP.md) |
| MySQL | 3306 | [MySQL.md](MySQL.md) |
| MSSQL | 1433, 1434/udp | [MSSQL.md](MSSQL.md) |
| Oracle TNS | 1521 | [Oracle-TNS.md](Oracle-TNS.md) |
| IPMI | 623/udp | [IPMI.md](IPMI.md) |
| Remoto Linux (SSH, Rsync, R-services) | 22, 873, 512-514 | [Remoto-Linux.md](Remoto-Linux.md) |
| Remoto Windows (RDP, WinRM, WMI) | 3389, 5985/5986, 135 | [Remoto-Windows.md](Remoto-Windows.md) |

> Para el escaneo de puertos inicial y la fuerza bruta, ver [../01-Enumeracion-servicios.md](../01-Enumeracion-servicios.md).
> Para web (80/443) hay página propia: [../02-Web.md](../02-Web.md).

---

## Principios de enumeración

1. **Cada puerto abierto es una puerta.** Enumera **todos** los servicios antes de intentar explotar ninguno.
2. **Las versiones importan.** Anota la versión exacta de cada servicio (banner). Muchas entradas en OSCP son un CVE de una versión concreta.
3. **Lo que descubres en un servicio sirve en otro.** Un usuario visto por SNMP se prueba en SSH; una contraseña de un `.conf` se prueba en SMB; un nombre de dominio de un certificado TLS se prueba en LDAP.
4. **Anónimo y por defecto primero.** Antes de fuerza bruta: acceso anónimo (FTP, SMB null session, NFS), credenciales por defecto (`sa`, `root` sin pass, `public` en SNMP).
5. **Documenta mientras enumeras.** Copia comando + salida relevante. Lo necesitarás para el informe.

## Metodología de enumeración (capas)

```
1. Infraestructura      → ¿qué máquinas y qué sistemas operativos hay?
2. Host                 → ¿qué puertos/servicios expone cada máquina?
3. Servicio             → ¿qué versión, qué config, qué permite sin auth?
4. Contenido            → shares, bases de datos, correos, ficheros, usuarios
5. Vía de entrada       → versión vulnerable, credencial, mala configuración
```

## Flujo estándar por máquina

```bash
# 0) Variables
export IP=10.10.10.10 RANGE=10.10.10.0/24 LHOST=$(ip -4 -o addr show tun0 2>/dev/null | awk '{print $4}' | cut -d/ -f1)
mkdir -p ~/oscp/$IP/{scans,loot} && cd ~/oscp/$IP

# 1) Puertos TCP (todos) + UDP (top)
nmap -p- --open -sS --min-rate 5000 -n -Pn $IP -oN scans/allports.txt
ports=$(grep -oP '\d{1,5}/open' scans/allports.txt | cut -d/ -f1 | paste -sd, -)
nmap -p$ports -sVC -O $IP -oN scans/detailed.txt
sudo nmap -sU --top-ports 100 $IP -oN scans/udp.txt

# 2) Abre la página de CADA servicio detectado y sigue su checklist
```

## Truco: mapear puerto → servicio rápido

```bash
grep -E '^[0-9]+/(tcp|udp)\s+open' scans/detailed.txt
```

> Regla anti-bloqueo: si no encuentras vía de entrada, casi siempre falta profundidad en **una** de estas páginas. Vuelve y completa el checklist entero del servicio.
