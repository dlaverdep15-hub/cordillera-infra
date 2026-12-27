## Why
`subir` solo comprueba la entrada (mTLS y web). Las necesidades N1 a N8 deben comprobarse sobre el ambiente desplegado sin pasos manuales, y el gobierno de cambios debe quedar escrito para un equipo de una sola persona.

## What Changes
- Flujo `validar`, que `subir` ejecuta al final y que también se puede lanzar solo.
- Sección de gobierno en el README, con la excepción de revisión declarada.

## Capabilities
### New Capabilities
- `validacion`: comprobación automática de las necesidades sobre el ambiente desplegado.
