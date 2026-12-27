## Why

Faltan requisitos pedidos: el dominio `pipelaverde.platfform.loc`, el montaje `/auditoria-pipe` y los escáneres Trivy, KICS y de certificados.

## What Changes

- El certificado ficticio usa `pipelaverde.platfform.loc` y se valida.
- El servidor monta la auditoría en `/auditoria-pipe` en solo lectura.
- El pipeline de seguridad suma Trivy y KICS y bloquea ante hallazgos altos.

Fuera de alcance: certificado de una autoridad pública.

## Capabilities

### New Capabilities
- `certificado`: dominio y validación del certificado.
- `montajes`: sistemas de archivos del servidor.
- `escaneo-seguridad`: escáneres que bloquean.

### Modified Capabilities

Ninguna.

## Impact

`bootstrap/`, `ansible/`, `terraform/`, workflows.
