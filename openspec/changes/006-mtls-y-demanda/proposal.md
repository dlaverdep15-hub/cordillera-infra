## Why

Se pide TLS mutuo y poder levantar y destruir el ambiente solo cuando se vaya a mostrar.

## What Changes

- El balanceador exige certificado de cliente emitido por una CA propia de pruebas.
- El apply deja de ejecutarse al fusionar en `main`: se lanza a mano con el workflow `subir`. Esto reemplaza el disparo automático descrito para la entrega.
- El workflow `destruir` elimina el ambiente, incluidos los datos de prueba, previa confirmación escrita.

Fuera de alcance: CA pública, revocación de certificados de cliente, ambientes productivos.

## Capabilities

### New Capabilities
- `tls-mutuo`: autenticación del cliente en el balanceador.
- `despliegue-bajo-demanda`: subida y destrucción manuales.

### Modified Capabilities

Ninguna.

## Impact

`bootstrap/`, `terraform/`, workflows, README.
