# Cordillera Pagos: infraestructura del servicio de comprobantes

Empresa y datos ficticios. Especificación en `openspec/`, diagrama en `docs/arquitectura.md`.

## Estructura

| Carpeta | Contenido |
|---|---|
| `openspec/` | Propuesta, requisitos, diseño y tareas (SDD con OpenSpec) |
| `bootstrap/` | Estado remoto, identidades OIDC, registro, red de construcción |
| `terraform/` | Ambiente (un `.tfvars` y un `.backend.hcl` por ambiente) |
| `packer/`, `ansible/` | Imagen dorada del servidor |
| `policy/` | Políticas Conftest sobre el plan |
| `.github/workflows/` | `ci.yml` llama a `_quality`, `_security`, `_plan` y `_apply` |

## Cómo ejecutarlo

Todo corre en GitHub Actions; no hace falta clonar nada.

1. Una vez: federación OIDC y los secretos `WIF_PROVIDER` y `WIF_SERVICE_ACCOUNT` en el repositorio.
2. Cada pull request valida la especificación, revisa calidad y seguridad, y publica el plan.
3. Actions → `subir`, desde `main`: prepara APIs, estado y certificados, construye la imagen si falta, aplica y prueba. Fusionar no crea recursos.

Verificación: `subir` comprueba que sin certificado de cliente la conexión se rechaza, que con él `/health` responde 200 y que la entrada web responde. El certificado y la llave del cliente de prueba están en los secretos `cp-client-cert` y `cp-client-key`.


Al terminar, `subir` ejecuta `validar`, que publica una tabla N1 a N8 (también se puede lanzar solo). Reemplaza la VM, así que hay una interrupción breve.

## Gobierno de cambios

- **Control definido:** nada llega a `main` sin pull request, comprobaciones en verde (especificación, calidad, seguridad y plan) y una aprobación de otra persona.
- **Despliegue:** fusionar no crea recursos; `subir` se lanza a mano desde `main` y `destruir` exige escribir la confirmación. No hay aprobación por ambiente: quien aprobaría es quien lanza. En un equipo se activa con un ambiente protegido.
- **Excepción declarada:** este caso lo desarrolla una sola persona, así que no existe un segundo revisor. El administrador fusiona omitiendo la aprobación; el pull request, las comprobaciones y el historial quedan como rastro. N6 se cumple en auditoría, **no** en revisión por un par.
- **Cómo se cierra en un equipo:** agregar un segundo revisor, activar la regla también para administradores y exigir aprobadores en los ambientes de GitHub.

## Trazabilidad

| N | Requisito (OpenSpec) | Recurso | Verificación |
|---|---|---|---|
| N1 | acceso-publico: HTTPS única | `lb.tf`, `navegador.tf` | workflow `subir` |
| N2 | acceso-publico: sin exposición | `compute.tf`, `network.tf` | `terraform test`, Conftest |
| N3 | almacenamiento: 5 años y Coldline a los 90 días | `storage.tf` | `terraform test`; borrar la VM y leer |
| N4 | almacenamiento: no borrables | `storage.tf`, `iam.tf` | borrar desde la VM devuelve 403 |
| N5 | computo: reemplazo ≤ 5 min | MIG en `compute.tf` | borrar la instancia y cronometrar |
| N6 | entrega: revisión y auditoría; todo acceso registrado | workflows, `audit.tf`, protección de `main` | historial de PR; registro de un acceso |
| N7 | entrega: reconstrucción < 1 h | bootstrap + pipeline | ensayo cronometrado |
| N8 | control-costo | etiquetas, tamaños | estimación, Conftest |

## Supuestos

Ver `openspec/changes/001-linea-base/design.md` (S1 a S5).

## Costo mensual estimado (us-central1)

| Concepto | USD |
|---|---|
| Regla de reenvío del balanceador | ~18 |
| 2 VM E2 2 vCPU / 4 GB | ~80 |
| Disco, almacenamiento, logs, secretos, registro | 5 a 20 |
| **Total** | **~103 a 118** (límite: 150) |

Es una estimación manual; confírmala con la calculadora de precios antes de entregar.

## Decisiones que conviene conocer

- **Contenedor opcional.** El proveedor no soporta contenedores: por defecto el servicio es un proceso nativo (`app_image = ""`). La imagen del portal es un extra para simular funcionamiento.
- **FUSE solo lectura.** `/app-pipe` se monta en lectura; las cargas van por la API porque FUSE no escribe en buckets con retención.
- **Retención sin candado** en pruebas (`lock_retention = false`), porque el candado es irreversible.

## Destrucción

Actions → `destruir`, desde `main`, escribiendo `DESTRUIR`. Quita la retención sin candado, borra los datos de prueba y destruye el ambiente. Conserva el estado y la federación; imágenes y certificados solo se borran si se marca la casilla.

## Evidencia del plan

[Ejecución del pipeline con el plan exitoso](https://github.com/dlaverdep15-hub/cordillera-infra/actions/runs/52047806488).

## Iteraciones

- Iteración 1, línea base: cambio `001-linea-base`.
- Iteración 2, ciclo de vida a los 90 días y registro de accesos: cambio `002-archivado-y-auditoria`, con su especificación confirmada antes del código.

## Qué quedó fuera o sin verificar

- El ambiente no se ha desplegado: las tareas que exigen la VM siguen sin marcar en `openspec/`.
- Las dos iteraciones se entregan en un solo pull request.
- El pipeline usa una sola cuenta de servicio para plan y aplicación.
- Multizona, WAF, CMEK, estimación de costo en el PR (Infracost) y drift programado.

## Declaración de uso de IA

Herramienta: Claude (Anthropic).

- Generó la especificación, el código, los pipelines y la documentación a partir de las necesidades y decisiones del autor.
- Corrigió los fallos que mostraron las ejecuciones: formato, shellcheck, hallazgos de los escáneres y permisos.
- El autor ejecutó en Cloud Shell la federación y los permisos, y decidió usar una sola identidad para los cuatro repositorios.
- Correcciones manuales del autor sobre el código: ninguna registrada hasta ahora.
