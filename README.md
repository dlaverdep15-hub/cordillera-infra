# Cordillera Pagos: infraestructura del servicio de comprobantes

Empresa y datos ficticios. Especificación en `openspec/`, diagrama en `docs/arquitectura.md`, gobierno en `docs/gobierno.md`.

![Arquitectura](docs/arquitectura.png)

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


Al terminar, `subir` ejecuta `validar`, que publica una tabla N1 a N8 (también se puede lanzar solo). Elimina una de las dos VM para medir la recuperación. El flujo `evidencia` muestra los comprobantes cargados y su registro de auditoría.

## Direcciones de acceso

| Entrada | Dirección | Para qué |
|---|---|---|
| Comercios (mTLS) | `https://pipelaverde.platfform.loc` sobre la IP de salida `url` | Exige certificado de cliente; certificado autofirmado |
| Navegador | `https://<ip-con-guiones>.nip.io` (salida `browser_url`) | Demostración del portal; certificado público de Google |

`.loc` no existe en el DNS público, así que el dominio solo se resuelve con una entrada local (`curl --resolve pipelaverde.platfform.loc:443:<ip>`). Por eso el navegador entra por `nip.io`. Con un dominio propio se publica un registro A y ambas entradas pueden unificarse.

Para consultar quién cargó un archivo: el registro de auditoría guarda la cuenta de la VM, y el usuario del portal queda en el metadato `subido_por` del objeto.

## Gobierno de cambios

- Nada llega a `main` sin pull request y comprobaciones en verde (especificación, calidad, seguridad y plan).
- En un equipo, grupos de GitHub aprueban tanto los pull requests como los despliegues. Ver `docs/gobierno.md`.
- **Excepción en este caso:** hay una sola persona. El administrador fusiona sin segunda revisión y el despliegue no pide aprobación. N6 se cumple en auditoría, **no** en revisión por un par.

## Trazabilidad

| N | Requisito (OpenSpec) | Recurso | Verificación |
|---|---|---|---|
| N1 | acceso-publico: HTTPS única | `lb.tf`, `navegador.tf` | workflow `subir` |
| N2 | acceso-publico: sin exposición | `compute.tf`, `network.tf` | `terraform test`, Conftest |
| N3 | almacenamiento: 5 años y Coldline a los 90 días | `storage.tf` | `terraform test`, `validar` |
| N4 | almacenamiento: no borrables | `storage.tf`, `iam.tf` | `validar`: la retención rechaza el borrado de la versión |
| N5 | computo: reemplazo ≤ 5 min | MIG en `compute.tf` | `validar`: borra una VM y mide el tiempo sin respuesta |
| N6 | entrega: revisión y auditoría; todo acceso registrado | workflows, `audit.tf`, protección de `main` | historial de PR, `evidencia` |
| N7 | entrega: reconstrucción < 1 h | bootstrap + pipeline | tiempo de `subir` desde cero |
| N8 | control-costo | etiquetas, tamaños | estimación, Conftest |

## Supuestos

| # | Supuesto |
|---|---|
| S1 | Menos de 10.000 comprobantes al día |
| S2 | PDF promedio de 200 KB; menos de 60 GB nuevos al mes |
| S3 | Egreso menor a 20 GB al mes |
| S4 | No se tolera perder comprobantes confirmados; la caché local es desechable |
| S5 | No se entregan dominio ni certificado: autofirmado para `pipelaverde.platfform.loc` |

Las decisiones de diseño están en `openspec/changes/*/design.md`.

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

[Ejecución reciente con el plan exitoso](https://github.com/dlaverdep15-hub/cordillera-infra/actions/runs/52188254650).

## Iteraciones

- Iteración 1, línea base: cambio `001-linea-base`, [pull request #1](https://github.com/dlaverdep15-hub/cordillera-infra/pull/1).
- Iteración 2, ciclo de vida a los 90 días y registro de accesos: cambio `002-archivado-y-auditoria`, [pull request #2](https://github.com/dlaverdep15-hub/cordillera-infra/pull/2), aparte, con la especificación confirmada antes del código y su plan comentado. Se cerró sin fusionar y su contenido llegó a `main` en el [#4](https://github.com/dlaverdep15-hub/cordillera-infra/pull/4). Como no había ambiente desplegado, su plan muestra la creación completa y no solo las diferencias.

## Qué quedó fuera o sin verificar

- Segunda persona revisora y aprobación de despliegues (ver gobierno).
- El pipeline usa una sola cuenta de servicio para plan y aplicación.
- El portal de navegador usa una segunda dirección, además de la de los comercios (N1).
- Las dos VM están en la misma zona: no cubre la caída de una zona.
- WAF, CMEK, estimación de costo en el PR (Infracost) y drift programado.

## Declaración de uso de IA

Herramienta: Claude (Anthropic).

- Generó la especificación, el código, los pipelines y la documentación a partir de las necesidades y decisiones del autor.
- Corrigió los fallos que mostraron las ejecuciones: formato, shellcheck, hallazgos de los escáneres y permisos.
- El autor ejecutó en Cloud Shell la federación y los permisos, y decidió usar una sola identidad para los cuatro repositorios.
- Correcciones manuales del autor sobre el código: ninguna registrada hasta ahora.
