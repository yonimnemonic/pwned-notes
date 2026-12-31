# OSCP — Metodología paso a paso

> Sigue las fases **en orden, de arriba abajo, por cada host**. Cada paso dice qué lanzar y a qué fase saltar.
> **Regla de oro:** enumera antes de explotar. Si te atascas, casi siempre falta enumeración.

```
FASE 0  Preparación del entorno y variables
FASE 1  Escaneo de puertos            → ¿qué servicios?
FASE 2  Enumeración por servicio      → aquí sale el 80% del ataque
FASE 3  Búsqueda de vector            → searchsploit + web + credenciales
FASE 4  Explotación / acceso inicial  → shell (10 pts)
FASE 5  Post-explotación / estabilizar
FASE 6  Escalada de privilegios       → root / SYSTEM (10 pts)
FASE 7  Loot y pivoting               → ¿credenciales? ¿otra red? ¿AD?
FASE 8  Documentar (capturas + proof.txt)
```

> Reparto de puntos: standalone 20 c/u (10 acceso + 10 privesc). Set AD 40. Ver [reglas en el README](README.md).

---

## FASE 0 — Preparación

```bash
# Variables de trabajo (expórtalas al empezar cada máquina)
export IP=10.10.10.10
export RANGE=10.10.10.0/24
export LHOST=$(ip -4 addr show tun0 | grep -oP '(?<=inet\s)\d+(\.\d+){3}')
export LPORT=443
echo "$IP | $RANGE | $LHOST:$LPORT"

# Carpeta de trabajo y notas
mkdir -p ~/oscp/$IP/{scans,loot,exploits,www,priv} && cd ~/oscp/$IP

# Conectividad
ping -c2 $IP
```

**Gestión del tiempo (examen 24 h):** no te claves más de ~1,5–2 h en una máquina sin avanzar. Si no sacas acceso inicial, rota a otra y vuelve. Documenta **sobre la marcha**, no al final.

---

## FASE 1 — Escaneo de puertos

```bash
# 1) Todos los puertos TCP, rápido
nmap -p- --open -sS --min-rate 5000 -n -Pn $IP -oN scans/allports.txt

# 2) Extraer puertos abiertos a variable (misma función que en eJPT)
ports=$(grep -oP '\d{1,5}/open' scans/allports.txt | cut -d/ -f1 | paste -sd, -)
echo $ports

# 3) Versión + scripts default + SO sobre esos puertos
nmap -p$ports -sVC -O $IP -oN scans/detailed.txt

# 4) UDP top-100 (SNMP 161, TFTP 69, SNMP, IKE…)
sudo nmap -sU --top-ports 100 $IP -oN scans/udp.txt
```

**Decisión → salta a la sección del servicio en [`Comandos/01-Enumeracion-servicios.md`](Comandos/01-Enumeracion-servicios.md):**

| Puerto | Servicio | | Puerto | Servicio |
|--------|----------|---|--------|----------|
| 21 | FTP | | 445/139 | SMB |
| 22 | SSH | | 161/udp | SNMP |
| 25/110/143 | Correo | | 1433/3306 | MSSQL/MySQL |
| 53 | DNS | | 2049 | NFS |
| 80/443/8080 | HTTP(S) | | 3389 | RDP |
| 88/389/636 | **Kerberos/LDAP → es AD** | | 5985/5986 | WinRM |

> Si ves **88 (Kerberos) + 389 (LDAP) + 445**, es un **controlador de dominio** → ve directo a [`Comandos/05-Active-Directory.md`](Comandos/05-Active-Directory.md).

---

## FASE 2 — Enumeración por servicio

Enumera **todos** los servicios antes de explotar. Anota versiones exactas. Detalle de comandos por servicio en [`Comandos/01-Enumeracion-servicios.md`](Comandos/01-Enumeracion-servicios.md) y, si hay web, en [`Comandos/02-Web.md`](Comandos/02-Web.md).

Checklist mínimo por máquina:
- [ ] Versiones exactas de cada servicio anotadas.
- [ ] Web: `whatweb`, `nikto`, fuzzing de directorios **y** de ficheros con extensiones (`php,txt,html,asp,aspx`).
- [ ] SMB: shares con sesión nula y con credenciales.
- [ ] ¿Credenciales por defecto? ¿anónimo? (FTP, SMB, MSSQL `sa`, etc.)
- [ ] Guardar todo usuario/credencial encontrada en `loot/creds.txt`.

---

## FASE 3 — Búsqueda de vector

```bash
# Exploits públicos por versión exacta (actualiza primero)
searchsploit -u
searchsploit <servicio> <version>
searchsploit -m <id>        # copia el exploit a la carpeta actual
# Lee SIEMPRE el exploit antes de ejecutarlo (puertos, LHOST hardcodeado, etc.)
```

Vías habituales de acceso inicial:
1. **Exploit público** sobre una versión vulnerable (lee y adapta el código).
2. **Vulnerabilidad web** → LFI, upload de webshell, SQLi manual, deserialización, RCE de CMS.
3. **Credenciales** → por defecto, reutilizadas, encontradas en shares/ficheros, o fuerza bruta dirigida.
4. **Configuración débil** → FTP anónimo con escritura en webroot, NFS con `no_root_squash`, etc.

> ⚠️ Nada de SQLmap ni Nessus en el examen. SQLi **a mano** (ver `Comandos/02-Web.md`). Metasploit solo en 1 máquina.

---

## FASE 4 — Explotación (acceso inicial)

- Levanta el listener **antes** de disparar: `nc -lvnp $LPORT` (o `rlwrap nc -lvnp $LPORT`).
- Prefiere puertos de salida comunes (80/443) para el reverse shell.
- Payloads y shells en [`Comandos/08-Shells-y-TTY.md`](Comandos/08-Shells-y-TTY.md).
- `msfvenom` y `multi/handler` están permitidos contra todas las máquinas; el **payload Meterpreter**, solo contra la máquina en la que "gastes" Metasploit.

En cuanto tengas shell → **estabiliza** (FASE 5) y captura `local.txt`.

---

## FASE 5 — Post-explotación / estabilizar

```bash
# Upgrade a TTY (Linux)
python3 -c 'import pty; pty.spawn("/bin/bash")'   # o script -qc /bin/bash /dev/null
# Ctrl+Z
stty raw -echo; fg
# Enter, luego:
export TERM=xterm; export SHELL=/bin/bash
stty rows 50 columns 200   # ajusta a tu terminal (stty -a)
```

- Captura `local.txt` **con la IP visible** (`ip a` / `ipconfig`). Ver [capturas obligatorias](Informe/Capturas-obligatorias.md).
- Identifica quién eres y dónde estás: `id` / `whoami /all`, `hostname`, red, procesos.

---

## FASE 6 — Escalada de privilegios

- **Linux:** [`Comandos/03-Privesc-Linux.md`](Comandos/03-Privesc-Linux.md) — empieza por `sudo -l`, SUID, cron, capabilities, kernel, servicios internos.
- **Windows:** [`Comandos/04-Privesc-Windows.md`](Comandos/04-Privesc-Windows.md) — empieza por `whoami /priv`, servicios, rutas sin comillas, AlwaysInstallElevated, tokens.
- Corre un enumerador (**linPEAS / winPEAS**) pero **entiende** el hallazgo antes de explotarlo.

Al ser root/SYSTEM → captura `proof.txt` **con la IP visible**.

---

## FASE 7 — Loot y pivoting

```bash
# Busca credenciales/archivos reutilizables
# Linux
cat /home/*/.bash_history 2>/dev/null; cat /etc/passwd; find / -name "*.conf" 2>/dev/null
# Windows
type C:\Users\*\Desktop\*.txt 2>nul
```

- ¿Hay una **segunda red** o un host interno? → [`Comandos/06-Pivoting-PortForwarding.md`](Comandos/06-Pivoting-PortForwarding.md) (recuerda: **sin Metasploit** para pivotar).
- ¿Credenciales de dominio? → [`Comandos/05-Active-Directory.md`](Comandos/05-Active-Directory.md).
- Reutiliza credenciales entre máquinas (password spraying, pass-the-hash).

---

## FASE 8 — Documentar

- Rellena la nota en [`Maquinas/_Plantilla-maquina.md`](Maquinas/_Plantilla-maquina.md) (copia por máquina).
- Verifica que tienes **todas** las capturas de [`Informe/Capturas-obligatorias.md`](Informe/Capturas-obligatorias.md): cada `local.txt`/`proof.txt` con IP, pasos reproducibles.
- Pasa lo nuevo a `Comandos/`.

---

## Qué probar cuando me atasco (checklist anti-bloqueo)

1. ¿Escaneé **todos** los puertos TCP (`-p-`) y UDP top-100?
2. ¿Fuzzeé la web con **extensiones** y con un diccionario grande? ¿Subcarpetas recursivas? ¿vhosts?
3. ¿Probé **todas** las credenciales encontradas en **todos** los servicios (reutilización)?
4. ¿Miré el código fuente HTML, comentarios, `robots.txt`, JS, cabeceras?
5. ¿Enumeré SMB con sesión nula y con credenciales (shares + ficheros dentro)?
6. ¿Busqué la versión exacta en searchsploit **y** en Google/exploit-db?
7. ¿Revisé usuarios del sistema y reutilicé sus nombres para fuerza bruta?
8. ¿Hay un servicio escuchando **solo en localhost** (`ss -tlnp`) que requiera port-forward?
9. Para privesc: `sudo -l`, SUID, cron, capabilities, servicios, `/etc/passwd` escribible, kernel.
10. Si nada funciona: **revert** la máquina (puede estar rota) y rota a otra.
