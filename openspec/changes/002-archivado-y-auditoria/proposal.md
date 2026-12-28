## Why

La iteración 2 del caso pide que los comprobantes con más de 90 días pasen a una clase de almacenamiento más económica y que se registren todos los accesos al almacenamiento.

## What Changes

- Regla de ciclo de vida STANDARD a COLDLINE a los 90 días sobre el bucket de comprobantes.
- Registros de acceso a datos de Cloud Storage y exportación a un bucket de auditoría con retención.
- Permisos de logging para las identidades de plan y apply (requiere volver a aplicar el arranque).

Fuera de alcance: alertas sobre accesos, tableros y archivado en clase Archive.

## Capabilities

### New Capabilities
- `archivado-comprobantes`: cambio de clase por antigüedad.
- `auditoria-accesos`: registro y conservación de accesos.

### Modified Capabilities

Ninguna.

## Impact

`terraform/storage.tf`, `terraform/audit.tf`, `bootstrap/iam.tf`. La VM, la red y el balanceador no cambian.
