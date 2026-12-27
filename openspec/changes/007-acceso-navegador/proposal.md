## Why

La solución debe poder probarse desde cualquier navegador, con ingreso y carga de archivos. `pipelaverde.platfform.loc` no es un dominio público (`.loc` no existe en internet) y el mTLS exige un certificado de cliente.

## What Changes

- Segunda entrada pública `https://<ip>.nip.io`, con certificado administrado por Google, sin certificado de cliente y protegida por el inicio de sesión del portal.
- La entrada `pipelaverde.platfform.loc` conserva el mTLS para integraciones entre sistemas.
- `subir` construye y despliega el portal, y genera un usuario de demostración.

Fuera de alcance: dominio propio registrado, WAF, múltiples usuarios.

## Capabilities

### New Capabilities
- `acceso-navegador`: entrada pública para personas.

### Modified Capabilities

Ninguna.

## Impact

`terraform/`, `bootstrap/`, workflows.
