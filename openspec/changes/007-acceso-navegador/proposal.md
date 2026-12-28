## Why

La solución debe poder probarse desde cualquier navegador, con ingreso y carga de archivos.

## What Changes

- Entrada pública `https://<ip>.nip.io`, con certificado administrado por Google y protegida por el inicio de sesión del portal.
- `subir` construye y despliega el portal, y genera un usuario de demostración.

Fuera de alcance: dominio propio registrado, WAF, múltiples usuarios.

## Capabilities

### New Capabilities
- `acceso-navegador`: entrada pública para personas.

### Modified Capabilities

Ninguna.

## Impact

`terraform/`, `bootstrap/`, workflows.
