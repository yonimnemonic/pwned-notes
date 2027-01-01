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
| **F1** / **F2** | *buffer* A | copiar / pegar en un portapapeles aparte, el A |
| **F3** / **F4** | *buffer* B | copiar / pegar en otro más, el B |

> En la terminal, copiar/pegar lleva **Shift** (Ctrl+Shift+C/V). El `Ctrl+C` a secas **corta el proceso en marcha**, no copia.
> F1 a F4 sirven para llevar varias cosas a la vez, por ejemplo la IP en A y un usuario en B. Si tu teclado sube el brillo o el volumen del Mac al pulsarlas, añade la tecla **Fn**.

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

El escritorio tiene **tres niveles**, y cada uno lleva sus teclas:

| Nivel | Qué es | Teclas |
|-------|--------|--------|
| **Escritorio** | cada número de la barra de arriba | **Ctrl + win** |
| **Ventana** (bspwm) | un programa: una terminal, Firefox… | **Ctrl + win** |
| **División** o **pestaña** (kitty) | un trozo dentro de la misma terminal | **Ctrl + Shift** |

La ventana activa es la que tiene el **borde de color** (morado en el tema original).

> En otras guías de AutoBSPWM el modificador es `Windows` a secas. Aquí es **Ctrl + win**, porque VMware y el Mac se quedan con muchas combinaciones de la tecla Cmd.
> **Ctrl+win+H** (*help*) enseña la lista de atajos en pantalla, leída de la configuración real.

### Abrir y cerrar

| Atajo | Origen | Qué hace |
|-------|--------|----------|
| **Ctrl+win+Enter** | — | terminal nueva (kitty) |
| **Ctrl+win+Shift+Enter** | — | terminal nueva **debajo** de la actual |
| **Ctrl+win+D** | *drun* (*desktop run*) | buscador de programas (rofi); Escape lo cierra |
| **Ctrl+win+B** | *browser* | Firefox |
| **Ctrl+win+Shift+B** | *Burp* | Burp Suite |
| **Ctrl+win+Q** | *quit* | cerrar la ventana |
| **Ctrl+win+Shift+Q** | *quit* | forzar el cierre si no responde |

### Moverte entre ventanas y escritorios

| Atajo | Origen | Qué hace |
|-------|--------|----------|
| **Ctrl+win+flechas** | — | pasar a la ventana de ese lado |
| **Ctrl+win+1…9, 0** | — | ir a ese escritorio (el 0 es el 10) |
| **Ctrl+win+Tab** | — | volver al último escritorio |
| **Ctrl+win+Shift+1…9, 0** | — | llevar la ventana a ese escritorio |

### Cómo se ve la ventana

| Atajo | Origen | Qué hace |
|-------|--------|----------|
| **Ctrl+win+T** | *tiled* | en mosaico, repartiendo la pantalla (lo normal) |
| **Ctrl+win+S** | — | flotante, suelta por encima (con lo mismo vuelve) |
| **Ctrl+win+F** | *fullscreen* | pantalla completa, tapa la barra (con lo mismo vuelve) |
| **Ctrl+win+M** | *monocle* | solo esa ventana, con la barra a la vista (con lo mismo vuelve) |

### Mover y cambiar el tamaño

| Atajo | Origen | Qué hace |
|-------|--------|----------|
| **Ctrl+win+Shift+flechas** | — | en mosaico, cambia su sitio con la vecina; flotante, la desplaza |
| **Ctrl+win+Y** / **O** | — | más estrecha / más ancha |
| **Ctrl+win+U** / **I** | — | más baja / más alta |
| **Ctrl+win+E** | *equal* | igualar todas las ventanas |

Y, U, I y O están seguidas en el teclado: las de los extremos cambian el ancho y las del medio, el alto.

En mosaico las ventanas **siempre llenan la pantalla**: lo que una pierde, lo gana la de al lado. Si una está sola no se puede encoger; ponla flotante con **Ctrl+win+S**.

**Con el ratón:** mantén **win** y arrastra con el **botón derecho** para cambiar el tamaño, o con el **izquierdo** para mover la ventana.

> Para estudiar: Firefox ancha y la terminal estrecha, ajustando con **Y / O**.

### Elegir dónde se abre la próxima ventana (preselección)

Son **dos pasos**: primero la N y, en menos de tres segundos, la flecha.

| Atajo | Origen | Qué hace |
|-------|--------|----------|
| **Ctrl+win+N** y luego **flecha** | *new* | marca ese lado; lo siguiente que abras irá ahí |
| **Ctrl+win+N** y luego **Espacio** | *new* | quita la marca |

Ejemplo: **Ctrl+win+N**, **→**, **Ctrl+win+B** abre Firefox a la derecha de la terminal.

### Sistema

| Atajo | Origen | Qué hace |
|-------|--------|----------|
| **Ctrl+win+H** | *help* | ver los atajos en pantalla |
| **Ctrl+win+L** | *lock* | bloquear; se sale con tu contraseña y Enter |
| **Ctrl+win+A** | — | captura de una zona de pantalla |
| **Ctrl+win+ +** / **-** | — | subir / bajar el volumen |
| **Ctrl+win+Shift+M** | *mute* | silenciar o devolver el sonido |
| **Ctrl+win+W** | — | elegir tema; «original» vuelve al aspecto de siempre |
| **Ctrl+win+P** | *polybar* | relanzar la barra de arriba |
| **Ctrl+win+R** | *restart* | reiniciar bspwm sin cerrar las ventanas |
| **Ctrl+win+Escape** | — | recargar los atajos y el teclado español |
| **Ctrl+win+Supr** | — | menú para bloquear, cerrar sesión, reiniciar o apagar (en un teclado de Mac vale también la tecla de borrar) |

### Divisiones dentro de kitty

Una **división** (*split*) es un trozo de la misma ventana de terminal. No es una ventana de bspwm, por eso lleva **Ctrl + Shift**.

| Atajo | Origen | Qué hace |
|-------|--------|----------|
| **Ctrl+Shift+Enter** | — | división nueva al lado |
| **Ctrl+Shift+O** | — | división nueva debajo |
| **Ctrl+Shift+flechas** | — | moverte entre divisiones |
| **Ctrl+Shift+Z** | *zoom* | ampliar esa división (con lo mismo vuelve) |
| **Ctrl+Shift+L** | *layout* | cambiar cómo se reparten las divisiones |
| **Ctrl+Shift+W** | *window* | cerrar la división o la pestaña |
| **Ctrl+Shift+R** | *resize* | entrar en el modo de cambiar tamaño |

Dentro del modo **Ctrl+Shift+R**, suelta todo y pulsa una sola letra:

| Tecla | Origen | La división queda… |
|-------|--------|--------------------|
| **W** | *wider* | más ancha |
| **N** | *narrower* | más estrecha |
| **T** | *taller* | más alta |
| **S** | *shorter* | más baja |
| **R** | *reset* | como al principio |
| **Escape** | — | sale del modo |

### Pestañas de kitty

| Atajo | Origen | Qué hace |
|-------|--------|----------|
| **Ctrl+Shift+T** | *tab* | pestaña nueva en la misma carpeta |
| **Ctrl+Tab** / **Ctrl+Shift+Tab** | *tab* | pestaña siguiente / anterior |
| **Ctrl+Shift+win+T** | *title* | ponerle nombre a la pestaña |
| **Ctrl+Shift+F** | *find* | ver y buscar en todo lo que ha salido (`/` busca, `q` sale) |

### Práctica de cinco minutos

1. **Ctrl+win+2** (escritorio vacío) → **Ctrl+win+Enter** (terminal).
2. **Ctrl+win+N**, **→**, **Ctrl+win+B**: Firefox a la derecha.
3. **Ctrl+win+←** (vuelves a la terminal) → **Ctrl+win+Shift+Enter** (otra debajo).
4. **Ctrl+win+I** dos veces (más alta) → **Ctrl+win+E** (todas iguales).
5. **Ctrl+win+M** (solo esa) → **Ctrl+win+M** (vuelven todas).
6. **Ctrl+Shift+Enter** (división) → **Ctrl+Shift+←** (cambias) → **Ctrl+Shift+W** (la cierras).
7. **Ctrl+Shift+T** (pestaña) → **Ctrl+Shift+win+T**, escribe `nmap` y Enter → **Ctrl+Tab** (cambias).
8. **Ctrl+win+Shift+3** (mandas la ventana al 3) → **Ctrl+win+3** (vas con ella) → **Ctrl+win+Tab** (vuelves).

> La configuración real está en `~/.config/sxhkd/sxhkdrc` (Ctrl+win) y `~/.config/kitty/kitty.conf` (Ctrl+Shift). Si un atajo no responde, compruébalo con **Ctrl+win+H**.
