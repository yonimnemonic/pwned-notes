# Plantilla de informe OSCP

> El informe se entrega **después** del examen (normalmente 24 h) y es obligatorio para aprobar. OffSec ofrece una plantilla oficial; esta es una guía en español para no dejarte nada.
> Objetivo: que un tercero pueda **reproducir** cada compromiso leyendo tu informe.

---

## Portada
- Título: *OffSec Certified Professional (OSCP+) Exam Report*
- Tu nombre, OSID, email
- Fecha del examen

## 1. Introducción / Resumen ejecutivo
- Breve descripción del examen y del alcance (IPs objetivo).
- Resumen de resultados: qué máquinas se comprometieron y puntos obtenidos.

## 2. Requisitos de la prueba (boilerplate OffSec)
- Copia el texto estándar de la plantilla oficial.

## 3. Metodología de alto nivel
- Enumeración → explotación → post-explotación → escalada.

---

## 4. Por cada máquina (repite esta sección)

### Host: <NOMBRE> — <IP>  (<puntos> pts)

#### 4.1 Enumeración de servicios
- Escaneo de puertos (comando + salida relevante).
- Captura.

#### 4.2 Explotación / acceso inicial
- **Vulnerabilidad:** nombre + referencia (CVE/exploit-db si aplica).
- **Pasos exactos** (comandos reproducibles, uno a uno).
- Captura de la shell obtenida.
- `local.txt`: valor + captura con IP.

#### 4.3 Escalada de privilegios
- **Vector** + explicación de por qué funciona.
- **Pasos exactos.**
- Captura de la shell root/SYSTEM.
- `proof.txt`: valor + captura con IP.

---

## 5. Set de Active Directory (si aplica)
- Diagrama/flujo: breach inicial → enumeración → lateral → DC.
- Por cada host: credenciales usadas, técnica (Kerberoasting, PtH, DCSync…), `proof.txt` + IP.

## 6. Apéndices (opcional)
- Comandos completos, scripts usados, referencias.

---

### Notas de entrega
- Formato: **PDF**. Súbelo donde indique OffSec dentro del plazo.
- Reproducibilidad: comandos literales, sin pasos "mágicos".
- No incluyas flags sin su captura correspondiente.
- Revisa que cada `local.txt`/`proof.txt` tenga su captura con IP visible antes de enviar.
