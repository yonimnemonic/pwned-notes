# Recon de dominio / OSINT (footprinting pasivo)

> Reconocimiento **pasivo**: reunir información sin tocar (o tocando lo mínimo) al objetivo. Útil para descubrir dominios, subdominios, hosts, tecnologías, correos y nombres de usuario que luego se prueban activamente.
> En OSCP el objetivo suele venir dado por IP, así que esto pesa menos que en un pentest real, pero las mismas técnicas aplican a **vhosts** y a dominios internos de **Active Directory**.

## 🧭 Ruta rápida

1. Saca **dominio y subdominios** (whois, DNS, certificado TLS, crt.sh) y añádelos a `/etc/hosts`.
2. **Fuzzea vhosts** por cabecera Host; un vhost oculto suele ser la entrada.
3. Reúne **nombres de usuario/correos** → `loot/users.txt` (spraying en AD y servicios).
4. Apunta el **stack tecnológico** → versiones a buscar.
- **Deja el OSINT y pasa a los servicios activos si:** ya tienes hosts, usuarios y tecnología; el recon pasivo no es un fin en sí.

---

## 1. Información del dominio (pasivo)

```bash
whois $DOMAIN
whois $IP
# Registros DNS públicos
dig +short A $DOMAIN
dig +short MX $DOMAIN        # servidores de correo
dig +short NS $DOMAIN        # servidores de nombres
dig +short TXT $DOMAIN       # SPF/DKIM, a veces filtra servicios
dig +short ANY $DOMAIN
host -t mx $DOMAIN
```

### Certificados TLS (muy útil para subdominios)
```bash
# crt.sh muestra subdominios de certificados emitidos
curl -s "https://crt.sh/?q=%25.$DOMAIN&output=json" | jq -r '.[].name_value' | sort -u
```
- El **Subject Alternative Name** de un certificado suele revelar subdominios y nombres internos. También se ve a mano: visita `https://$IP` y mira el certificado (CN/SAN).

## 2. Subdominios y vhosts

```bash
# Pasivo
subfinder -d $DOMAIN -silent
assetfinder --subs-only $DOMAIN
# Activo (brute de subdominios por DNS)
ffuf -u http://$DOMAIN -H "Host: FUZZ.$DOMAIN" -w /usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt -fs <tam_baseline>
gobuster dns -d $DOMAIN -w /usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt
```

**Opciones:**

| Opción | Origen | Qué hace |
|--------|--------|----------|
| `dig +short MX/NS/TXT` | — | registros de correo / nombres / texto |
| `ffuf -H "Host: FUZZ…"` | *header* | fuzz de vhosts por la cabecera Host |
| `ffuf -fs` | *filter size* | oculta respuestas de ese tamaño (ruido) |
| `subfinder -d` | *domain* | subdominios de forma pasiva |
> **vhost fuzzing** (cuando una IP sirve varios sitios por cabecera `Host`): fija `-fs` al tamaño de la respuesta por defecto para filtrar el ruido. Un vhost oculto (p. ej. `dev.$DOMAIN`, `intranet.$DOMAIN`) suele ser la vía de entrada. Recuerda añadir el nombre a `/etc/hosts`.

```bash
echo "$IP  $DOMAIN dev.$DOMAIN intranet.$DOMAIN" | sudo tee -a /etc/hosts
```

## 3. Tecnología del sitio

```bash
whatweb -a3 http://$IP
curl -sI http://$IP                  # cabeceras: Server, X-Powered-By, Set-Cookie
# Wappalyzer / BuiltWith (navegador) para stack completo
```

## 4. Personas / correos / usuarios (OSINT)

```bash
theHarvester -d $DOMAIN -b all       # correos, hosts, nombres
# Patrones de usuario a partir de nombres (para spraying/brute dirigido):
#   jdoe, j.doe, john.doe, doej, john  → genera listas con username-anarchy
username-anarchy -i nombres.txt
```
- Formatos de correo (`nombre.apellido@dominio`) → base para **usuarios de dominio** y password spraying en AD.

## 5. Recursos en la nube / repos

```bash
# Buckets S3 y similares a partir del nombre de empresa (si aplica)
# Google dorks manuales (sin herramientas de IA):
#   site:$DOMAIN ext:pdf | ext:xls | ext:conf
#   inurl:$DOMAIN intitle:index.of
# GitHub: busca el nombre de la empresa/dominio por credenciales filtradas
```

## 6. Metadatos de documentos

```bash
exiftool documento.pdf        # autor, software, rutas, a veces usuarios de dominio
```

---

## Qué llevarte de aquí

- [ ] Lista de **subdominios/vhosts** → añadidos a `/etc/hosts` y fuzzeados.
- [ ] **Dominio interno** (de certificado TLS o DNS) → insumo para AD/LDAP.
- [ ] Lista de **nombres de usuario** candidatos → `loot/users.txt`.
- [ ] **Servidores de correo** (MX) → footprinting de SMTP/IMAP.
- [ ] Stack tecnológico del sitio → versiones a buscar en searchsploit.

> En el examen no uses IA ni servicios comerciales de OSINT; el recon pasivo clásico (whois, dig, crt.sh, certificados, dorks manuales) sí está permitido.
