## Why
Con una sola VM, perderla deja el servicio caído mientras arranca otra (448 s medidos, N5 exige 300 como máximo).

## What Changes
- El grupo pasa a dos instancias.
- `validar` mide el tiempo sin servicio al borrar una de las dos.

## Capabilities
### New Capabilities
- `alta-disponibilidad`: el servicio sigue atendiendo al perder una instancia.
