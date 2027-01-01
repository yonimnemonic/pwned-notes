# SNMP (161/udp, 162/udp traps)

> Protocolo de gestión de red sobre **UDP**. Muy jugoso: una **community string** de solo lectura (típicamente `public`) puede filtrar usuarios, procesos, software instalado, puertos, rutas e incluso contraseñas en texto claro. SNMPv1/v2c no cifran nada; v3 sí usa auth.
> Qué buscamos: **community strings válidas** y toda la **información del sistema** que expongan.

## 🧭 Ruta rápida

1. Descubre la **community string** (`public` primero; si no, `onesixtyone`).
2. **`snmpwalk` completo** y guárdalo en `loot/`.
3. Busca en la salida: **usuarios**, **procesos con argumentos** (¿contraseñas?), software, puertos internos.
4. ¿Community **`private`** (escritura)? → posible ejecución de comandos (NET-SNMP-EXTEND).
- **Deja SNMP y pasa al siguiente si:** ninguna community responde.

---

## 1. Detección (recuerda: es UDP)

```bash
sudo nmap -sU -p161 -sV $IP
sudo nmap -sU -p161 --script "snmp-info,snmp-interfaces,snmp-processes,snmp-netstat,snmp-sysdescr" $IP
```

## 2. Descubrir la community string

```bash
onesixtyone -c /usr/share/seclists/Discovery/SNMP/common-snmp-community-strings.txt $IP
onesixtyone -c /usr/share/seclists/Discovery/SNMP/snmp.txt $IP
# fuerza bruta de community con hydra
hydra -P /usr/share/seclists/Discovery/SNMP/common-snmp-community-strings.txt $IP snmp
```
Comunes: `public` (lectura), `private` (lectura/escritura), `manager`, `community`, nombre de la empresa.

## 3. Volcado completo (snmpwalk)

```bash
# v2c con la community encontrada
snmpwalk -v2c -c public $IP
snmpwalk -v2c -c public $IP 2>/dev/null > loot/snmp_full.txt   # ¡guárdalo!
# v1
snmpwalk -v1 -c public $IP
# bulkwalk (más rápido)
snmpbulkwalk -v2c -c public $IP
```

**Opciones:**

| Opción | Origen | Qué hace |
|--------|--------|----------|
| `-v2c` / `-v1` | *version* | versión del protocolo SNMP |
| `-c` | *community* | la community string (p. ej. `public`) |
| `onesixtyone -c` | — | fichero de communities a probar |
| `snmpbulkwalk` | *bulk* | recorre por lotes (más rápido que `snmpwalk`) |

## 4. OIDs útiles (ramas concretas)

```bash
snmpwalk -v2c -c public $IP 1.3.6.1.2.1.25.1.6.0        # nº de procesos
snmpwalk -v2c -c public $IP 1.3.6.1.2.1.25.4.2.1.2      # nombres de procesos
snmpwalk -v2c -c public $IP 1.3.6.1.2.1.25.4.2.1.4      # rutas de procesos
snmpwalk -v2c -c public $IP 1.3.6.1.2.1.25.6.3.1.2      # software instalado
snmpwalk -v2c -c public $IP 1.3.6.1.2.1.25.2.3.1.4      # unidades de almacenamiento
snmpwalk -v2c -c public $IP 1.3.6.1.2.1.6.13.1.3        # puertos TCP locales
snmpwalk -v2c -c public $IP 1.3.6.1.4.1.77.1.2.25       # usuarios (Windows LanMan)
snmpwalk -v2c -c public $IP 1.3.6.1.2.1.1               # system (descripción, uptime)
snmpwalk -v2c -c public $IP NET-SNMP-EXTEND-MIB::nsExtendObjects   # comandos extend (a veces ejecuta scripts)
```

## 5. Herramientas de alto nivel

```bash
snmp-check $IP -c public           # resumen legible (usuarios, procesos, red, software)
braa public@$IP:.1.3.6.*           # walk rápido por múltiples OIDs
```

## 6. Qué buscar en la salida

- **Usuarios del sistema** → `loot/users.txt`.
- **Procesos con argumentos** → a veces incluyen contraseñas en la línea de comandos.
- **Software y versiones** → CVEs.
- **Rutas y recursos** → pistas para LFI, shares, webroots.
- **Community `private` (escritura)** → se puede modificar config (p. ej. `NET-SNMP-EXTEND` para ejecutar comandos).

## 7. Qué llevarte

- [ ] Community string válida (lectura/escritura).
- [ ] `snmpwalk` completo guardado en `loot/`.
- [ ] Usuarios, procesos (¿con credenciales?), software, puertos internos.
- [ ] Vía de entrada o insumo para otros servicios.
