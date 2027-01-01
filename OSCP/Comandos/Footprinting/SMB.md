# SMB / NetBIOS / RPC (139, 445)

> Compartición de archivos de Windows (y **Samba** en Linux). Es **el servicio más rentable** en enumeración: shares, usuarios, políticas, versión del SO y, a veces, RCE directo.
> Qué buscamos: **sesión nula/anónima**, **shares legibles/escribibles**, **usuarios y grupos**, **política de contraseñas**, **versión vulnerable** (EternalBlue, SambaCry) y **credenciales reutilizables**.

## 🧭 Ruta rápida

1. **Versión/SO y dominio** (`nxc smb $IP`, `smb-os-discovery`).
2. **Sesión nula/anónima** → shares, usuarios, política (`smbclient -N -L`, `rpcclient -U '' -N`, `enum4linux-ng -A`).
3. Si hay **shares legibles** → descárgalos y busca credenciales/claves.
4. Si tienes **credenciales** → ¿es admin local? ("Pwn3d!") → ejecución de comandos (psexec/wmiexec).
5. ¿Versión vulnerable (MS17-010, SambaCry)? → exploit (manual, para no gastar Metasploit).
6. Guarda **todos los usuarios** → spraying en el resto de servicios.
- **Deja SMB y pasa al siguiente si:** sin sesión nula, sin shares útiles, sin versión vulnerable y sin credenciales que probar (pero vuelve cuando consigas credenciales en otro sitio).

---

## 1. Versión y sistema operativo

```bash
nmap -p139,445 -sV -sC $IP
nmap -p445 --script smb-os-discovery,smb-security-mode,smb-protocols $IP
# netexec muestra SO, dominio, nombre, SMB signing
nxc smb $IP
```
Fíjate en: nombre de equipo, **dominio/workgroup**, versión de Windows/Samba, **SMB signing** (si está desactivado → relay), SMBv1 (peligroso).

## 2. Sesión nula / anónima (sin credenciales)

```bash
# Listar shares
smbclient -N -L //$IP/
smbmap -H $IP -u '' -p ''
smbmap -H $IP -u guest -p ''
nxc smb $IP -u '' -p '' --shares
nxc smb $IP -u 'guest' -p '' --shares
# enum por RPC (usuarios, grupos, política)
rpcclient -U '' -N $IP
enum4linux-ng -A $IP
```

**Opciones:**

| Opción | Origen | Qué hace |
|--------|--------|----------|
| `smbclient -N` | *no pass* | sesión nula (sin contraseña) |
| `smbclient -L` | *list* | lista los shares del servidor |
| `-U 'user%pass'` | *user* | usuario (y contraseña tras el `%`) |
| `smbmap -H` | *host* | objetivo; `-r`/`-R` recorren el share |
| `nxc ... --shares/--users` | — | lista shares / usuarios del equipo |
| `rpcclient -U '' -N` | — | conexión RPC con sesión nula |
| `enum4linux-ng -A` | *all* | lanza toda la enumeración de golpe |
Dentro de `rpcclient`:
```
srvinfo                 # info del servidor
enumdomusers            # usuarios del dominio
enumdomgroups           # grupos
querydominfo            # info del dominio / política
getdompwinfo            # política de contraseñas (longitud mín, lockout)
lookupnames administrator
lsaenumsid
```

## 3. RID brute (descubrir usuarios sin lista)

```bash
nxc smb $IP -u '' -p '' --rid-brute
nxc smb $IP -u guest -p '' --rid-brute 10000
# impacket
impacket-lookupsid $IP/guest@$IP -no-pass
```

## 4. Enumerar shares y su contenido

```bash
# Listar
smbclient -N -L //$IP/
# Conectar a un share
smbclient //$IP/<share> -N
smbclient //$IP/<share> -U '<user>%<pass>'
# Dentro: ls, cd, get <f>, mget *, prompt off, recurse on
# Mapa de permisos (R/W por share)
smbmap -H $IP -u <user> -p <pass>
smbmap -H $IP -u <user> -p <pass> -R <share>      # recursivo
smbmap -H $IP -u <user> -p <pass> -R <share> -A '.*'   # descarga coincidencias
# Spider automático con netexec
nxc smb $IP -u <user> -p <pass> -M spider_plus
```
Shares a vigilar: `IPC$`, `ADMIN$`, `C$` (administrativos), y sobre todo shares **personalizados** (`backups`, `shares`, `profiles$`, `SYSVOL`/`NETLOGON` en DC).

### Descargar un share entero
```bash
smbget -R smb://$IP/<share> -U <user>
mkdir loot/<share> && cd loot/<share>
smbclient //$IP/<share> -U '<user>%<pass>' -c 'prompt off; recurse on; mget *'
```

## 5. Con credenciales: usuarios, grupos, política, sesiones

```bash
nxc smb $IP -u <user> -p <pass> --users
nxc smb $IP -u <user> -p <pass> --groups
nxc smb $IP -u <user> -p <pass> --pass-pol
nxc smb $IP -u <user> -p <pass> --sessions
nxc smb $IP -u <user> -p <pass> --loggedon-users
# ¿la cuenta es admin local? (aparece "Pwn3d!")
nxc smb $IP -u <user> -p <pass>
```

## 6. Ejecución de comandos (si la cuenta es admin local)

```bash
impacket-psexec  $DOMAIN/<user>:<pass>@$IP     # crea servicio (ruidoso)
impacket-wmiexec $DOMAIN/<user>:<pass>@$IP     # vía WMI (más sigiloso)
impacket-smbexec $DOMAIN/<user>:<pass>@$IP
nxc smb $IP -u <user> -p <pass> -x 'whoami'    # comando suelto
# Pass-the-hash
impacket-psexec $DOMAIN/<user>@$IP -hashes :<nthash>
nxc smb $IP -u <user> -H <nthash> -x 'whoami'
```

## 7. Versiones vulnerables

```bash
nmap -p445 --script "smb-vuln-*" $IP
```
- **MS17-010 (EternalBlue)** → Windows 7/2008/2012 sin parchear. Usa el exploit **manual** (AutoBlue) para no gastar Metasploit; si decides gastarlo, es un candidato clásico.
- **SambaCry (CVE-2017-7494)** → Samba 3.5–4.x con share escribible: subes un `.so` y el servidor lo carga → RCE.
- **SMBGhost (CVE-2020-0796)** → SMBv3 compresión, Windows 10/2019.

## 8. Fuerza bruta / spraying

```bash
nxc smb $IP -u users.txt -p pass.txt --continue-on-success
nxc smb $IP -u users.txt -p users.txt --no-bruteforce   # user==pass
hydra -L users.txt -P pass.txt smb://$IP
```
> ⚠️ Mira la **política de lockout** (`--pass-pol`) antes de rociar contraseñas, o bloquearás cuentas.

## 9. Qué llevarte

- [ ] Versión SMB/SO y **dominio/workgroup**.
- [ ] ¿Sesión nula? → shares, usuarios, grupos, política.
- [ ] Shares legibles → descargados y revisados (`loot/`).
- [ ] Shares **escribibles** → posible subida de payload / SCF / LNK.
- [ ] Lista de usuarios → `loot/users.txt` (para spraying en todos los servicios).
- [ ] ¿Cuenta admin local ("Pwn3d!")? → ejecución de comandos.
- [ ] ¿Versión vulnerable (MS17-010, SambaCry)?
