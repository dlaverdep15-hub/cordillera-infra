## Why
Faltan requisitos pedidos: el montaje `/auditoria-pipe` y los escáneres Trivy y KICS.


## What Changes

- El servidor monta la auditoría en `/auditoria-pipe` en solo lectura.
- El pipeline de seguridad suma Trivy y KICS y bloquea ante hallazgos altos.


## Capabilities

### New Capabilities
- `montajes`: sistemas de archivos del servidor.
- `escaneo-seguridad`: escáneres que bloquean.

### Modified Capabilities

Ninguna.

## Impact

`bootstrap/`, `ansible/`, `terraform/`, workflows.
