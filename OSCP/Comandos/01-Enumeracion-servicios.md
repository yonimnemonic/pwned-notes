# Comandos — Enumeración de servicios (escaneo + índice)

> Punto de partida de la enumeración: **escaneo de puertos** y **índice** hacia la chuleta detallada de cada servicio.
> Las páginas a fondo de footprinting están en [`Footprinting/`](Footprinting/README.md).
> Variables: `$IP`, `$RANGE`, `$DOMAIN`, `$LHOST`. Guarda salidas en `scans/` y credenciales en `loot/creds.txt`.

## Nmap — escaneo base

```bash
# 1) Todos los puertos TCP, rápido
nmap -p- --open -sS --min-rate 5000 -n -Pn $IP -oN scans/allports.txt
# 2) Extraer puertos abiertos a variable
ports=$(grep -oP '\d{1,5}/open' scans/allports.txt | cut -d/ -f1 | paste -sd, -)
echo $ports
# 3) Versión + scripts default + SO sobre los abiertos
nmap -p$ports -sVC -O $IP -oN scans/detailed.txt
# 4) UDP top-100 (SNMP 161, IPMI 623, DNS 53, TFTP 69…)
sudo nmap -sU --top-ports 100 $IP -oN scans/udp.txt
# 5) Scripts de vulnerabilidad (NSE — permitido en examen)
nmap -p$ports --script vuln $IP -oN scans/vuln.txt
```

### Opciones de nmap — qué significa cada flag (y de dónde viene)

| Flag | Origen (inglés) | Qué hace |
|------|-----------------|----------|
| `-sS` | *scan SYN* | escaneo SYN "medio abierto": rápido y discreto (requiere root) |
| `-sT` | *scan TCP connect* | conexión TCP completa; sin root, y es lo que usa proxychains |
| `-sU` | *scan UDP* | escaneo de puertos UDP (lento, poco fiable) |
| `-sV` | *service / version* | detecta el servicio y su **versión** exacta |
| `-sC` | *scripts* (por defecto) | lanza los scripts NSE de serie (= `--script=default`) |
| `-O` | *OS* | intenta adivinar el **sistema operativo** |
| `-A` | *aggressive* | agresivo: junta `-sV`, `-O`, scripts y traceroute |
| `-Pn` | *no ping* | no hace descubrimiento por ping; da la máquina por viva |
| `-n` | *no DNS* | no resuelve nombres (más rápido) |
| `-p-` | *ports* | **todos** los 65535 puertos (`-p80,443` = solo esos) |
| `--min-rate` | — | mínimo de paquetes por segundo (sube la velocidad) |
| `-T4` | *timing* | plantilla de velocidad, de `0` (lenta) a `5` (muy rápida) |
| `-oN` | *output normal* | guarda la salida en texto legible |
| `-oG` | *output grepable* | salida en una línea por host, filtrable con `grep`/`awk` |
| `-oA` | *output all* | guarda en los **tres** formatos a la vez (normal, grepable, XML) |
| `-iL` | *input list* | lee la lista de objetivos de un fichero |
| `-v` | *verbose* | muestra más detalle mientras escanea |
| `--open` | — | enseña solo los puertos **abiertos** |
| `--script` | — | ejecuta scripts NSE concretos (`vuln`, `smb-enum-shares`…) |

> Truco: `nmap --help` y `man nmap` explican cualquier opción — y en el examen también puedes usarlos.
> Si un `-p-` con `--min-rate` se deja puertos, repite más lento: `nmap -p- -T3 $IP`. Para UDP, el escaneo es lento y poco fiable; confirma a mano los que importen.

## Índice de servicios → página detallada

| Puerto(s) | Servicio | Página |
|-----------|----------|--------|
| — | Recon de dominio / OSINT | [Footprinting/Dominio-OSINT.md](Footprinting/Dominio-OSINT.md) |
| 21 | FTP | [Footprinting/FTP.md](Footprinting/FTP.md) |
| 22 · 873 · 512-514 | SSH / Rsync / R-services | [Footprinting/Remoto-Linux.md](Footprinting/Remoto-Linux.md) |
| 25 · 465 · 587 | SMTP | [Footprinting/SMTP.md](Footprinting/SMTP.md) |
| 53 | DNS | [Footprinting/DNS.md](Footprinting/DNS.md) |
| 80 · 443 · 8080 | HTTP(S) / Web | [02-Web.md](02-Web.md) |
| 110 · 143 · 993 · 995 | IMAP / POP3 | [Footprinting/IMAP-POP3.md](Footprinting/IMAP-POP3.md) |
| 111 · 2049 | NFS | [Footprinting/NFS.md](Footprinting/NFS.md) |
| 135 · 5985 · 3389 | WMI / WinRM / RDP | [Footprinting/Remoto-Windows.md](Footprinting/Remoto-Windows.md) |
| 139 · 445 | SMB / RPC | [Footprinting/SMB.md](Footprinting/SMB.md) |
| 161/udp | SNMP | [Footprinting/SNMP.md](Footprinting/SNMP.md) |
| 623/udp | IPMI | [Footprinting/IPMI.md](Footprinting/IPMI.md) |
| 1433 | MSSQL | [Footprinting/MSSQL.md](Footprinting/MSSQL.md) |
| 1521 | Oracle TNS | [Footprinting/Oracle-TNS.md](Footprinting/Oracle-TNS.md) |
| 3306 | MySQL | [Footprinting/MySQL.md](Footprinting/MySQL.md) |
| 88 · 389 · 636 | Kerberos / LDAP → **AD** | [05-Active-Directory.md](05-Active-Directory.md) |

> 88 (Kerberos) + 389 (LDAP) + 445 juntos → **controlador de dominio**. Ve directo a Active Directory.

---

## Orden de prioridad cuando hay varios puertos

Cuando una máquina abre muchos servicios, atácalos en este orden aproximado (mayor probabilidad de entrada / más información primero):

1. **Web (80/443/8080)** — la vía más común; fuzzing + versión + código fuente.
2. **SMB (445)** — sesión nula, shares, usuarios; a veces RCE directo (MS17-010).
3. **FTP (21)** — anónimo / escritura en webroot.
4. **SNMP (161/udp)** — filtra usuarios y credenciales sin autenticar.
5. **NFS (2049)** — exports con datos o `no_root_squash`.
6. **Bases de datos (MSSQL 1433, MySQL 3306, Oracle 1521)** — acceso → RCE.
7. **Correo (SMTP 25, IMAP/POP3)** — enumerar usuarios / leer buzones.
8. **DNS (53)** — AXFR y pistas de dominio (¿AD?).
9. **Gestión remota (SSH 22, WinRM 5985, RDP 3389)** — normalmente la **salida** (shell) cuando ya tienes credenciales, no la entrada.

> Si ves **88 + 389 + 445** juntos → es un DC: prioriza [Active Directory](05-Active-Directory.md).
> Regla transversal: **toda credencial o usuario que encuentres, pruébalo en TODOS los servicios.**

## Resumen de rutas por servicio (qué mirar primero)

| Servicio | Primer movimiento | Si hay suerte | Página |
|----------|-------------------|---------------|--------|
| Web | fuzzing + versión + código fuente | LFI/upload/SQLi → RCE | [02-Web.md](02-Web.md) |
| FTP | login anónimo | escritura en webroot → webshell | [Footprinting/FTP.md](Footprinting/FTP.md) |
| SMB | sesión nula → shares/usuarios | admin local → psexec/wmiexec | [Footprinting/SMB.md](Footprinting/SMB.md) |
| SNMP | community `public` → snmpwalk | usuarios/credenciales en procesos | [Footprinting/SNMP.md](Footprinting/SNMP.md) |
| NFS | `showmount -e` → montar | `no_root_squash` → root | [Footprinting/NFS.md](Footprinting/NFS.md) |
| MySQL/MSSQL | acceso (sa/root/def) | xp_cmdshell / INTO OUTFILE → RCE | [Footprinting/MSSQL.md](Footprinting/MSSQL.md) |
| Oracle | SID + credenciales | `sysdba` → odat RCE | [Footprinting/Oracle-TNS.md](Footprinting/Oracle-TNS.md) |
| SMTP | VRFY/RCPT usuarios | brute en SSH/IMAP | [Footprinting/SMTP.md](Footprinting/SMTP.md) |
| DNS | AXFR | subdominios / ¿DC? | [Footprinting/DNS.md](Footprinting/DNS.md) |
| SSH/WinRM/RDP | usar credenciales | shell inicial | [Footprinting/Remoto-Linux.md](Footprinting/Remoto-Linux.md) · [Remoto-Windows.md](Footprinting/Remoto-Windows.md) |

---

## Fuerza bruta dirigida (cuando hay usuario válido)

```bash
# SSH / FTP / SMB
hydra -l <user> -P /usr/share/wordlists/rockyou.txt ssh://$IP -t 4
hydra -L users.txt -P pass.txt ftp://$IP -t 4
nxc smb $IP -u users.txt -p pass.txt --continue-on-success     # spraying
# Formulario web (POST) — ajusta el :F= al mensaje de error real
hydra -l admin -P rockyou.txt $IP http-post-form "/login.php:user=^USER^&pass=^PASS^:F=incorrect"
```
> En OSCP rinde más probar **credenciales ya encontradas** (reutilización, spraying) que lanzar rockyou a ciegas. Revisa la política de lockout antes de rociar.

## Recordatorio de reglas del examen
- Nmap (con NSE), Nikto, gobuster/feroxbuster/ffuf, Burp Free → **permitidos**.
- SQLmap, Nessus/OpenVAS, IA/chatbots → **prohibidos**.
- Metasploit/Meterpreter → solo **1 máquina**. `msfvenom` y `multi/handler` → todas.
