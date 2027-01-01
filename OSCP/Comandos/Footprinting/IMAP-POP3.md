# IMAP / POP3 (110, 143 · 993, 995 sobre TLS)

> Protocolos de **lectura** de correo. POP3 (110) descarga y suele borrar del servidor; IMAP (143) mantiene el correo en el servidor y soporta carpetas. Versiones TLS: POP3S 995, IMAPS 993.
> Qué buscamos: **acceso con credenciales** (encontradas en otros servicios) y el **contenido de los buzones** (credenciales, info interna, adjuntos).

## 🧭 Ruta rápida

1. Solo útil **con credenciales** (de SMTP, web, reutilización). Pruébalas.
2. Si entras → **lee los buzones**: contraseñas en texto, adjuntos, usuarios nuevos.
3. Amplía `loot/users.txt` y prueba lo encontrado en otros servicios.
- **Deja IMAP/POP3 y pasa al siguiente si:** no tienes credenciales válidas (vuelve cuando las consigas).

---

## 1. Detección

```bash
nmap -p110,143,993,995 -sV -sC $IP
nmap -p110,143,993,995 --script "imap-capabilities,pop3-capabilities" $IP
```

## 2. Conexión manual

### POP3 (110)
```bash
nc -nv $IP 110           # o: telnet $IP 110
USER <usuario>
PASS <contraseña>
STAT                     # nº de mensajes y tamaño
LIST                     # lista mensajes
RETR 1                   # lee el mensaje 1
DELE 1                   # borra (cuidado)
QUIT
```
### POP3S / IMAPS (TLS)
```bash
openssl s_client -connect $IP:995 -crlf        # POP3S
openssl s_client -connect $IP:993 -crlf        # IMAPS
```
### IMAP (143)
```bash
nc -nv $IP 143
a LOGIN <usuario> <contraseña>
a LIST "" "*"            # lista carpetas
a SELECT INBOX
a FETCH 1 BODY[]         # lee el mensaje 1 completo
a FETCH 1:* (FLAGS)
a LOGOUT
```

## 3. Validar / fuerza bruta de credenciales

```bash
# valida credenciales encontradas
nxc imap $IP -u users.txt -p pass.txt 2>/dev/null   # si tu versión lo soporta
hydra -L users.txt -P pass.txt -f $IP imap
hydra -L users.txt -P pass.txt -f $IP pop3
hydra -L users.txt -P pass.txt -f $IP pop3s
```

**Opciones:**

| Opción | Origen | Qué hace |
|--------|--------|----------|
| `hydra -L` / `-P` | *List* / *Passwords* | fichero de usuarios / de contraseñas |
| `hydra -l` / `-p` | minúsculas | un solo usuario / una sola contraseña |
| `hydra -f` | *finish* | para al primer acierto |
| `openssl s_client -crlf` | — | conecta por TLS enviando fin de línea CRLF |
> Úsalo con credenciales/usuarios ya descubiertos (p. ej. por SMTP). Ojo a lockouts.

## 4. Revisar los buzones (cliente cómodo)

```bash
# Evolution / Thunderbird en Kali para leer cómodamente, o por consola:
curl -k "imaps://$IP" --user '<user>:<pass>'
curl -k "imaps://$IP/INBOX;UID=1" --user '<user>:<pass>'
```

## 5. Qué buscar dentro del correo

- Contraseñas en texto claro (resets, "tu clave temporal es…").
- Configuraciones, VPNs, accesos a otros servicios.
- Adjuntos (documentos con credenciales, backups).
- Nombres/correos de más usuarios → ampliar `loot/users.txt`.

## 6. Qué llevarte

- [ ] ¿Credenciales válidas para algún buzón?
- [ ] Contenido revisado: credenciales, adjuntos, info interna → `loot/`.
- [ ] Usuarios adicionales descubiertos.
- [ ] Versión del servidor (por si hay CVE).
