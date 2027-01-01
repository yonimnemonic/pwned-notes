# DNS (53 tcp/udp)

> Servicio de nombres. En footprinting nos interesa por la **transferencia de zona** (AXFR), que puede volcar todos los registros de un dominio, y por el **brute de subdominios/registros**. En entornos **Active Directory**, el DC suele ser también el DNS y filtra nombres internos.
> Qué buscamos: **AXFR permitido**, **subdominios/hosts internos**, **registros SRV** (servicios de AD), y el **nombre de dominio interno**.

## 🧭 Ruta rápida

1. Intenta **transferencia de zona** (`dig axfr $DOMAIN @$IP`). Si sale → tienes todos los hosts; añádelos a `/etc/hosts`.
2. Si falla → **brute de subdominios/vhosts**.
3. Revisa **registros SRV**: si ves `_ldap._tcp.dc._msdcs` → es un **DC** → ve a [../05-Active-Directory.md](../05-Active-Directory.md).
4. Saca el **nombre de dominio interno** (insumo para AD/LDAP/Kerberos) y los **MX** (→ correo).
- **Deja DNS y pasa al siguiente si:** no hay AXFR, ni subdominios nuevos, ni pistas de dominio.

---

## 1. Detección y versión

```bash
nmap -p53 -sV -sC $IP
dig version.bind CHAOS TXT @$IP      # a veces revela la versión de BIND
nmap -p53 --script dns-nsid $IP
```

## 2. Consultas básicas

```bash
dig @$IP $DOMAIN                     # registro A
dig @$IP $DOMAIN ANY
dig @$IP -x $IP                      # PTR (resolución inversa)
dig @$IP $DOMAIN NS                  # servidores de nombres
dig @$IP $DOMAIN MX                  # correo
dig @$IP $DOMAIN SOA
host -t ns $DOMAIN $IP
nslookup
> server $IP
> $DOMAIN
```

## 3. Transferencia de zona (AXFR)

La joya: si está mal configurada, vuelca **todos** los registros.

```bash
dig axfr $DOMAIN @$IP
dig axfr @$IP $DOMAIN
# con host:
host -l $DOMAIN $IP
# automatizado:
dnsrecon -d $DOMAIN -n $IP -t axfr
fierce --domain $DOMAIN --dns-servers $IP
```

**Opciones:**

| Opción | Origen | Qué hace |
|--------|--------|----------|
| `dig axfr` | *AXFR* | pide la transferencia de zona completa |
| `dig @$IP` | — | usa ese servidor DNS concreto |
| `dig -x` | — | resolución inversa (IP → nombre, PTR) |
| `dig +short` | — | salida resumida, solo el dato |
| `dnsrecon -t` | *type* | tipo de prueba (`axfr`, `brt`, `std`…) |
| `host -l` | *list* | intenta transferencia de zona |
Si funciona, obtendrás subdominios, hosts internos, servidores de correo, etc. → añade a `/etc/hosts` y enumera cada uno.

### Receta: AXFR recursivo (re-enumera lo que encuentres)

Idea de fondo: **cada cosa nueva que aparece se vuelve a enumerar**. Un subdominio puede ser a su vez una zona con su propia transferencia.

```bash
# 1) Zona principal — lee la salida ENTERA (no filtres con grep: perderías registros)
dig axfr $DOMAIN @$IP
# 2) Por CADA subdominio que salga, intenta su transferencia
dig axfr sub.$DOMAIN @$IP
dig axfr otra.$DOMAIN @$IP
```

- **No uses `grep` sobre el AXFR:** léelo entero. El volcado trae muchos tipos de registro y filtrando es fácil dejarte hosts.
- Si una zona responde **«Transfer failed»**, no la permite: pasa a diccionario **contra esa zona concreta**, no contra el dominio principal (sección 4).

## 4. Brute de subdominios / hosts

```bash
dnsrecon -d $DOMAIN -n $IP -D /usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt -t brt
gobuster dns -d $DOMAIN -r $IP -w /usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt
ffuf -u http://$IP -H "Host: FUZZ.$DOMAIN" -w /usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt -fs <baseline>
```

Si una **zona concreta** no deja AXFR, lánzale el diccionario **a esa zona**, no al dominio raíz:

```bash
dnsenum --dnsserver $IP --enum -p 0 -s 0 -f /usr/share/seclists/Discovery/DNS/fierce-hostlist.txt sub.$DOMAIN
```

| Opción | Origen | Qué hace |
|--------|--------|----------|
| `--dnsserver` | — | usa ese servidor DNS |
| `-f` | *file* | diccionario de nombres a probar |
| `-p 0` / `-s 0` | *pages / scrape* | 0 páginas de buscador / 0 resultados scrapeados (solo brute DNS) |
| `--enum` | — | atajo de las opciones de enumeración habituales |

Si no sale nada, **cambia de diccionario**, de menor a mayor: `subdomains-top1million-5000.txt` → `subdomains-top1million-110000.txt`.

> ⚠️ **Lección:** el bucle de `dig` con el diccionario de 5000 contra el dominio principal tardó ~10 min y **no** sacó dos subdominios que el `axfr` sí dio al instante. Prueba siempre AXFR primero, y el diccionario contra la **zona correcta**.

## 5. Registros SRV (muy útil en Active Directory)

```bash
# Servicios de dominio (Kerberos, LDAP, etc.) → confirma que es un DC
dig @$IP _ldap._tcp.dc._msdcs.$DOMAIN SRV
dig @$IP _kerberos._tcp.$DOMAIN SRV
dig @$IP _gc._tcp.$DOMAIN SRV          # catálogo global
nmap -p53 --script dns-srv-enum --script-args "dns-srv-enum.domain=$DOMAIN" $IP
```
- Si ves `_ldap._tcp.dc._msdcs` → es un **controlador de dominio**. Ve a [../05-Active-Directory.md](../05-Active-Directory.md).

## 6. Resolución inversa del rango

```bash
dnsrecon -r 10.10.10.0/24 -n $IP     # PTR de todo el rango
```

## 7. Trampas y notas de entorno

- **SecLists en Kali:** `sudo apt install seclists` → quedan en `/usr/share/seclists`. (La ruta `/opt/useful/seclists` es la de las máquinas de HTB, no la de tu Kali.)
- **Enlaces de GitHub:** un enlace con `/blob/` descarga la **página web**, no el fichero. Para el contenido crudo usa el enlace **raw** (`raw.githubusercontent.com`) o el botón *Raw*.
- **`locate` no encuentra algo recién creado:** actualiza su índice antes con `sudo updatedb`.

## 8. Qué llevarte

- [ ] ¿AXFR permitido? → volcado de zona completo.
- [ ] Subdominios/hosts → `/etc/hosts` y enumerados uno a uno.
- [ ] **Nombre de dominio interno** (insumo para AD/LDAP/Kerberos).
- [ ] Registros SRV → ¿es un DC? ¿qué servicios?
- [ ] Servidores MX → footprinting de correo (SMTP/IMAP).
