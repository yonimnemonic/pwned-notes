# OSCP — Notas de comandos

> Vault/carpeta de preparación para el **OSCP+ (OffSec Certified Professional)**.
> Mismo estilo que mis notas del eJPTv2: **100% orientado a comandos**, por fases y por tema.
> Sustituye `$IP`, `$RANGE`, `$LHOST`, `$DOMAIN`, etc. por tus valores.

## Cómo está organizado

| Carpeta | Para qué sirve |
|---------|----------------|
| [`00-Metodologia.md`](00-Metodologia.md) | Qué hacer paso a paso en cada máquina y qué probar cuando me atasco. **Empieza siempre aquí.** |
| `Comandos/` | Chuletas por tema. Lo que descubra en cada máquina lo paso aquí. |
| `Maquinas/` | Una nota por máquina con plantilla fija: qué encontré, qué falló, qué aprendí. |
| `Informe/` | Plantilla de informe y lista de capturas obligatorias. El informe también cuenta para aprobar. |

### Comandos por tema
- [`Comandos/01-Enumeracion-servicios.md`](Comandos/01-Enumeracion-servicios.md) — escaneo nmap + índice de servicios.
- [`Comandos/Footprinting/`](Comandos/Footprinting/README.md) — **enumeración a fondo, una página por servicio** (FTP, SMB, NFS, DNS, SMTP, IMAP/POP3, SNMP, MySQL, MSSQL, Oracle TNS, IPMI, remoto Linux y Windows, OSINT).
- [`Comandos/02-Web.md`](Comandos/02-Web.md) — fuzzing, LFI/RFI, upload, SQLi manual, CMS.
- [`Comandos/03-Privesc-Linux.md`](Comandos/03-Privesc-Linux.md) — escalada de privilegios en Linux.
- [`Comandos/04-Privesc-Windows.md`](Comandos/04-Privesc-Windows.md) — escalada de privilegios en Windows.
- [`Comandos/05-Active-Directory.md`](Comandos/05-Active-Directory.md) — AD: enum, movimiento lateral, Kerberos, DCSync.
- [`Comandos/06-Pivoting-PortForwarding.md`](Comandos/06-Pivoting-PortForwarding.md) — pivoting, túneles, proxychains.
- [`Comandos/07-Transferencia-archivos.md`](Comandos/07-Transferencia-archivos.md) — subir/bajar archivos y shells estables.
- [`Comandos/08-Shells-y-TTY.md`](Comandos/08-Shells-y-TTY.md) — reverse/bind shells y upgrade a TTY.
- [`Comandos/09-Terminal-y-atajos.md`](Comandos/09-Terminal-y-atajos.md) — atajos de terminal (zsh/kitty/bspwm) y la función `extractPorts`.

## ⚠️ Reglas del examen (léelas antes de practicar — quiero automatizar bien y no fallar)

Fuente oficial: <https://help.offsec.com/hc/en-us/articles/360040165632> (Exam Guide). Verificado 2026-12-31.

- **Puntos:** 3 máquinas standalone de 20 pts (10 acceso inicial + 10 privesc) = 60. Set de **Active Directory** = 40 (10 + 10 + 20). Máximo 100.
- **Puntuación escalada:** los exámenes que empiezan **desde el 2026-12-01** usan puntuación escalada, no el 70/100 fijo de antes.
- **Active Directory = assumed breach:** te dan un usuario y contraseña del dominio para empezar.
- **PROHIBIDO:** spoofing (IP/ARP/DNS/NBNS), herramientas comerciales, **explotación automática (SQLmap)**, escáneres masivos de vulnerabilidades (**Nessus**, OpenVAS…), **IA / chatbots (ChatGPT, Gemini…)**, y cualquier función de una herramienta que haga eso.
- **Permitido explícitamente:** Nmap (con NSE), Nikto, Burp Free, DirBuster/gobuster/feroxbuster/ffuf (fuzzing manual).
- **Metasploit / Meterpreter:** solo contra **UNA** máquina a tu elección, y una vez usado queda fijado. **No se puede pivotar con Metasploit.** `multi/handler` y `msfvenom` sí se pueden usar contra todas.
- **Pruebas (local.txt / proof.txt):** leerlas con `type`/`cat` desde una shell **interactiva** en su ubicación original. Shell web = 0 puntos. Captura con el contenido **y** la IP del objetivo (`ipconfig`/`ip a`). Windows: shell SYSTEM/Administrator. Linux: shell root.
- **Reverts:** 24 disponibles, 1 reset.
- **Informe:** se entrega después; sin informe válido no hay aprobado.

> ⚠️ **No uses IA durante el examen** (esto incluye pedirme ayuda a mí). Estas notas son para prepararte **antes**; en el examen solo puedes consultar notas tuyas y documentación.

## Rutina al cerrar cada máquina
1. Guarda la nota en `Maquinas/` (qué funcionó, qué falló, qué aprendiste).
2. Pasa cualquier comando o truco nuevo al archivo de `Comandos/` que toque.
3. Anota el tiempo que tardaste y dónde te atascaste.
