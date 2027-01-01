# Terminal y atajos (zsh · kitty · bspwm)

> Atajos de terminal y del entorno para ir rápido, más la función `extractPorts` con su flujo de nmap.
> Pensado para **mi entorno**: Kali con **zsh**, terminal **kitty** y escritorio **bspwm** (AutoBSPWM). Si un atajo del entorno no responde, compruébalo en mis notas de AutoBSPWM o en la config.
> En mi teclado CoolBox (modo Mac), la tecla **`win`** de las tablas es la de **Opción (⌥)**; es también la tecla *Alt* de Linux.

## 🧭 Empieza por estos cuatro

Si solo memorizas cuatro, que sean estos: **Tab** (completar), **Ctrl+R** (buscar en el historial), **Ctrl+U** (borrar la línea) y **Ctrl+L** (limpiar pantalla). El resto van cayendo con el uso.

---

## extractPorts — sacar los puertos abiertos de un escaneo

Función que lee un escaneo de nmap en formato *grepable* (`-oG`), saca la IP y los puertos abiertos y te los copia al portapapeles separados por comas, listos para el segundo escaneo.

```bash
# 1) Dependencia para copiar al portapapeles
sudo apt install -y xclip

# 2) Añadir la función a zsh (Kali usa zsh, así que va en ~/.zshrc, no en .bashrc)
cat >> ~/.zshrc <<'EOF'

# Saca IP y puertos abiertos de un escaneo de nmap hecho con -oG
extractPorts() {
  [ -f "$1" ] || { echo "Uso: extractPorts fichero"; return 1; }
  local ip ports
  ip=$(grep -oP '^Host: \K\S+' "$1" | head -n 1)
  ports=$(grep -oP '\d{1,5}(?=/open)' "$1" | sort -nu | paste -sd,)
  echo "IP:      $ip"
  echo "Puertos: $ports"
  [ -n "$ports" ] && printf '%s' "$ports" | xclip -selection clipboard && echo "Copiados."
}
EOF

# 3) Recargar la config
source ~/.zshrc
```
> Comprueba si ya la tienes con `type extractPorts` (si dice *not found*, pega el bloque).

### Flujo de trabajo (tres pasos)

```bash
# 1) Escaneo rápido: ¿QUÉ puertos hay abiertos? (formato grepable)
sudo nmap -p- --open -sS --min-rate 5000 -n -Pn -oG allPorts $IP
# 2) Extraer y copiar los puertos
extractPorts allPorts           # pega con Ctrl+Shift+V
# 3) Escaneo a fondo SOLO de esos puertos
sudo nmap -sV -sC -p <PUERTOS> -oN targeted $IP
```

**Opciones** (detalle completo de nmap en [01-Enumeracion-servicios.md](01-Enumeracion-servicios.md)):

| Opción | Origen | Qué hace |
|--------|--------|----------|
| `--open` | — | enseña solo los puertos abiertos |
| `-sS` | *scan SYN* | no completa la conexión → más rápido |
| `-n` | *no DNS* | no resuelve nombres → ahorra tiempo |
| `-oG` | *output grepable* | formato de una línea, el que necesita `extractPorts` |
| `xclip -selection clipboard` | — | copia la entrada al portapapeles del sistema |

---

## Copiar y pegar (kitty)

| Atajo | Origen | Qué hace |
|-------|--------|----------|
| Seleccionar con el ratón | — | en kitty, seleccionar ya copia |
| **Ctrl+Shift+C** / **Ctrl+Shift+V** | *copy* / *paste* | copiar / pegar en la terminal |
| `comando \| xclip -sel clip` | — | copia la **salida** de un comando al portapapeles |

> En la terminal, copiar/pegar lleva **Shift** (Ctrl+Shift+C/V). El `Ctrl+C` a secas **corta el proceso en marcha**, no copia.

## Moverte y borrar en la línea (zsh)

| Atajo | Origen | Qué hace |
|-------|--------|----------|
| **Ctrl+A** / **Ctrl+E** | — / *end* | ir al principio / al final de la línea |
| **win+B** / **win+F** | *back* / *forward* | una palabra atrás / adelante |
| **Ctrl+W** | *word* | borrar la palabra anterior al cursor |
| **Ctrl+U** | — | borrar **toda la línea** (en zsh; en bash borra solo hasta el cursor) |
| **Ctrl+K** | *kill* | borrar del cursor hasta el final |
| **Ctrl+Y** | *yank* | recuperar (pegar) lo último que borraste |

## Pantalla y procesos

| Atajo | Origen | Qué hace |
|-------|--------|----------|
| **Ctrl+L** | — | limpiar la pantalla (como `clear`) |
| **Ctrl+C** | *cancel* | cortar el programa/escaneo en marcha (SIGINT) |
| **Ctrl+Z** y luego `fg` | *foreground* | pausar un programa y recuperarlo |
| **Ctrl+D** | — | fin de entrada / cerrar la shell (EOF) |

## Ahorrar tiempo

| Atajo | Origen | Qué hace |
|-------|--------|----------|
| **Tab** | — | completar comandos y rutas |
| **Ctrl+R** | *reverse search* | buscar en el historial de comandos |
| `sudo !!` | — | repetir el último comando con `sudo` |
| **win+.** | — | pegar la última palabra del comando anterior |

### Práctica de un minuto
Escribe `cat /etc/hosts` sin pulsar Enter → **Ctrl+A** (vas al inicio) → añade `sudo ` → **Ctrl+U** (borra la línea) → **Ctrl+Y** (la recuperas). En un par de días te salen solos.

---

## Atajos del entorno (bspwm + kitty)

En bspwm el modificador es **Ctrl + win** (la `win`/⌥ de tu teclado). Una ventana se selecciona cuando tiene el **borde morado**.

| Atajo | Origen | Qué hace |
|-------|--------|----------|
| **Ctrl+win+F** | *fullscreen* | pantalla completa (con lo mismo vuelve) |
| **Ctrl+win+M** | *monocle* | ver solo esa ventana, con la barra a la vista |
| **Ctrl+win+Shift+flechas** | — | mover la ventana de sitio |
| **Ctrl+win+Tab** | — | volver al último escritorio |
| **Ctrl+win+A** | — | captura de una zona de pantalla |
| **Ctrl+win+W** | — | elegir tema (p. ej. Grafito); la opción «original» restaura el prompt de serie |
| **Ctrl+win+P** | — | relanzar la barra si se queda colgada |

### Cambiar el tamaño de la ventana (bspwm)

En bspwm las ventanas **siempre llenan la pantalla**: lo que una pierde, lo gana la de al lado. Con **Ctrl + win**:

| Tecla | Tu ventana queda… |
|-------|-------------------|
| **U** | más baja |
| **I** | más alta |
| **Y** | más estrecha |
| **O** | más ancha |
| **E** (*equal*) | igual que las demás |

**Con el ratón:** mantén **win** y arrastra con el **botón derecho** para cambiar el tamaño, o con el **izquierdo** para mover la ventana.

> Para estudiar: Firefox ancha y la terminal estrecha, ajustando con **Y / O**.

### Redimensionar una división DENTRO de kitty

Distinto de lo anterior: esto ajusta las **divisiones** (*splits*) de una misma ventana de kitty, no las ventanas de bspwm.

| Atajo | Origen | Qué hace |
|-------|--------|----------|
| **Ctrl+Shift+R** → **W / N / T / S** | *resize · wider / narrower / taller / shorter* | entra en modo redimensionar y ajusta; **R** resetea, **Escape** termina |
| **Ctrl+Shift+Z** | *zoom* | amplía esa división un momento (con lo mismo vuelve) |

> El resto de atajos del entorno están en mis notas de **AutoBSPWM** (en la misma carpeta `pwned-notes`), que es la configuración real.
> Estos atajos son los de mi entorno; si alguno no responde, revisa la config de AutoBSPWM/kitty.
