# Capturas obligatorias (requisitos OffSec)

> Sin las capturas correctas, **el punto no cuenta** aunque hayas comprometido la máquina. Toma la captura en el momento, no "luego".
> Fuente: Exam Guide — <https://help.offsec.com/hc/en-us/articles/360040165632>

## Regla general para local.txt y proof.txt

Cada captura debe mostrar, **en la misma pantalla**:
1. El contenido del flag leído con `cat` (Linux) o `type` (Windows), **desde su ubicación original**.
2. La **IP del objetivo** obtenida en esa misma shell con `ip addr` / `ifconfig` (Linux) o `ipconfig` (Windows).

```bash
# Linux
cat /home/<user>/local.txt && ip addr
cat /root/proof.txt && ip addr
```
```cmd
:: Windows
type C:\Users\<user>\Desktop\local.txt & ipconfig
type C:\Users\Administrator\Desktop\proof.txt & ipconfig
```

## Requisitos clave

- ✅ Shell **interactiva** (SSH, nc, WinRM, meterpreter). ❌ Shell **web** = 0 puntos.
- ✅ Windows: privesc demostrado con shell **SYSTEM o Administrator**.
- ✅ Linux: privesc demostrado con shell **root**.
- ✅ El `proof.txt` se lee **después** de escalar, con la cuenta privilegiada.
- ✅ Captura de **cada paso** que el informe necesite para ser reproducible (enumeración relevante, exploit lanzado, shell obtenida, comando de privesc).
- ✅ Introduce el contenido de cada flag en el **panel de control** del examen antes de que termine.

## Checklist por máquina

Por cada standalone:
- [ ] Captura `local.txt` + IP
- [ ] Captura `proof.txt` + IP
- [ ] Capturas de los pasos de explotación y de privesc

Por cada host del set **AD**:
- [ ] Captura `proof.txt` + IP de cada máquina comprometida
- [ ] Capturas del flujo (credenciales, movimiento lateral, DC)

## Recomendaciones
- Nombra los ficheros de captura por máquina y paso: `return_local.png`, `return_privesc.png`…
- Guarda todo en una carpeta por máquina mientras trabajas.
- Copia los comandos exactos (con salida) además de las capturas: facilita escribir el informe.
