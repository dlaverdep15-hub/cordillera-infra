## Why

El proyecto GCP y la federación ya existen, y el despliegue debe hacerse solo desde GitHub Actions.

## What Changes

- Los pipelines usan los secretos `WIF_PROVIDER` y `WIF_SERVICE_ACCOUNT`.
- Un workflow `arranque` prepara APIs, estado, secretos, certificado e imagen.

Fuera de alcance: separar identidades de plan y apply mientras se use la cuenta existente.

## Capabilities

### New Capabilities
- `arranque-actions`: preparación del proyecto sin pasos locales.

### Modified Capabilities

Ninguna.

## Impact

Workflows y `bootstrap/`.
