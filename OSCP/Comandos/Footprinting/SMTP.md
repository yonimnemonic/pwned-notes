# SMTP (25, 465 SMTPS, 587 submission)

> Envío de correo. En footprinting interesa por la **enumeración de usuarios** (comandos `VRFY`/`EXPN`/`RCPT`), el **open relay**, y las **versiones vulnerables** de servidores como Exim, Sendmail o Postfix.
> Qué buscamos: **usuarios válidos del sistema**, **open relay**, **versión vulnerable**.

## 🧭 Ruta rápida

1. Banner y versión (¿Exim/Postfix/Sendmail? → searchsploit).
2. **Enumera usuarios** con `VRFY`/`RCPT`/`EXPN` → `loot/users.txt`.
3. Usa esos usuarios para **fuerza bruta** en SSH/IMAP/POP3/SMB.
4. ¿Open relay? (anótalo). ¿Versión con RCE? → exploit.
- **Deja SMTP y pasa al siguiente si:** no enumera usuarios y la versión no es vulnerable.

---

## 1. Banner y versión

```bash
nmap -p25,465,587 -sV -sC $IP
nc -nv $IP 25                 # lee el banner (220 ...)
telnet $IP 25
# TLS
openssl s_client -connect $IP:25 -starttls smtp
openssl s_client -connect $IP:465         # SMTPS directo
```
Anota software y versión (Exim/Postfix/Sendmail/Microsoft) → searchsploit.

## 2. Comandos del protocolo (manual)

```
HELO attacker.local
EHLO attacker.local        # muestra capacidades (AUTH, STARTTLS, VRFY...)
VRFY root                  # ¿existe el usuario? (250/252 = sí; 550 = no)
EXPN lista                 # expande una lista de distribución
QUIT
```
Prueba de entrega para confirmar un usuario (si VRFY está desactivado):
```
MAIL FROM:<test@attacker.local>
RCPT TO:<usuario@dominio>   # 250 = existe; 550 = no existe
```

## 3. Enumeración de usuarios automatizada

```bash
smtp-user-enum -M VRFY -U /usr/share/seclists/Usernames/Names/names.txt -t $IP
smtp-user-enum -M RCPT -U users.txt -D $DOMAIN -t $IP
smtp-user-enum -M EXPN -U users.txt -t $IP
nmap -p25 --script smtp-enum-users,smtp-commands $IP
```

**Opciones:**

| Opción | Origen | Qué hace |
|--------|--------|----------|
| `smtp-user-enum -M` | *mode* | método de enumeración: `VRFY`, `RCPT` o `EXPN` |
| `-U` | *users* | fichero de usuarios a probar |
| `-D` | *domain* | dominio (para el modo `RCPT`) |
| `-t` | *target* | IP objetivo |
| `openssl s_client -starttls smtp` | — | negocia TLS para hablar con el servicio |
- Modos: `VRFY`, `EXPN`, `RCPT`. Si uno está bloqueado, prueba otro.
- Usuarios válidos → `loot/users.txt` para fuerza bruta en SSH/IMAP/POP3/SMB.

## 4. Open relay

Un relay abierto permite enviar correo a terceros (spam/phishing). Para footprinting basta con detectarlo.

```bash
nmap -p25 --script smtp-open-relay $IP
# Prueba manual:
#   MAIL FROM:<a@externo.com>
#   RCPT TO:<b@otroexterno.com>   → 250 aceptado = relay abierto
```

## 5. Vulnerabilidades frecuentes

- **Exim** (varias RCE según versión, p. ej. CVE-2019-10149) → comprueba versión exacta.
- **Sendmail/Postfix** → menos habitual, pero revisa searchsploit por versión.
- **Usuario enumerado + contraseña débil** → acceso a buzón (IMAP/POP3) o al sistema (SSH).

## 6. Leer correo si obtienes credenciales → ver [IMAP-POP3.md](IMAP-POP3.md)

## 7. Qué llevarte

- [ ] Versión del servidor → searchsploit.
- [ ] Usuarios válidos (VRFY/RCPT/EXPN) → `loot/users.txt`.
- [ ] ¿Open relay? (anótalo).
- [ ] Capacidades `EHLO` (AUTH, STARTTLS).
