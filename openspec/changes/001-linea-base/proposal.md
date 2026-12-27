## Why

Cordillera Pagos (empresa ficticia) necesita reconstruir en la nube el servicio de comprobantes en PDF. El proveedor del software exige una máquina virtual Linux (licencia atada al host, sin soporte para contenedores ni serverless) y el negocio exige disponibilidad por HTTPS, comprobantes que no se puedan perder ni borrar durante 5 años, cambios revisados y un ambiente reconstruible desde el repositorio.

## What Changes

- Red privada en GCP con una VM sin IP pública y un balanceador de aplicaciones global con HTTPS.
- Bucket de comprobantes con retención de 5 años, versionado y sin acceso público.
- MIG zonal de tamaño 1 sobre una imagen dorada (Packer + Ansible) con autoreparación.
- Servidor de referencia con `/health` en el puerto 8080, reemplazable por el software del proveedor.
- Arranque (bootstrap) del estado remoto, identidades OIDC, certificado y registro de artefactos.
- Pipelines reutilizables de calidad, seguridad, plan y apply.

Fuera de alcance de esta iteración: archivado de comprobantes antiguos y registro de accesos (iteración 2).

## Capabilities

### New Capabilities
- `acceso-publico`: entrada HTTPS única y aislamiento del servidor (N1, N2).
- `almacenamiento-comprobantes`: durabilidad e inmutabilidad de los comprobantes (N3, N4).
- `computo-reemplazable`: servidor desechable con reemplazo acotado (N5).
- `entrega-infraestructura`: cambios revisados, auditables y reproducibles (N6, N7).
- `control-costo`: presupuesto y etiquetas (N8).

### Modified Capabilities

Ninguna.

## Impact

Proyecto GCP nuevo y dedicado. Repositorio `cordillera-infra`. El portal de carga vive en `cordillera-portal` y solo se despliega si se define `app_image`.
