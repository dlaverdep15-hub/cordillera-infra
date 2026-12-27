## Why

El portal necesita leer el hash de sus usuarios y la llave de sesión sin llaves en la imagen ni en el repositorio.

## What Changes

- Dos secretos creados en el arranque y lectura concedida solo a la identidad del servidor.

Fuera de alcance: rotación automática.

## Capabilities

### New Capabilities
- `secretos-portal`: acceso del servidor a los secretos del portal.

### Modified Capabilities

Ninguna.

## Impact

`bootstrap/main.tf`, `bootstrap/iam.tf`, `terraform/iam.tf`.
