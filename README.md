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
3. Actions → `subir`, desde `main`: prepara APIs, estado y secretos, construye la imagen si falta, aplica y prueba. Fusionar no crea recursos.

Verificación: `subir` espera a que `/login` responda 200 por HTTPS y luego ejecuta `validar`.


Al terminar, `subir` ejecuta `validar`, que publica una tabla N1 a N8 (también se puede lanzar solo). Elimina una de las dos VM para medir la recuperación. El flujo `evidencia` muestra los comprobantes cargados y su registro de auditoría.

## Dirección de acceso

Una sola: `https://<ip-con-guiones>.nip.io` (salida `url`), con IP estática y certificado público de Google. No se entregó un dominio; con uno propio se publica un registro A y se cambia el certificado.

Para consultar quién cargó un archivo: el registro de auditoría guarda la cuenta de la VM, y el usuario del portal queda en el metadato `subido_por` del objeto.

## Cómo agregar un segundo ambiente

El código de Terraform es el mismo; cambian los valores. La variable `env` ya admite `test` y `prod`, y los nombres de recursos salen de ella (`cp-<env>`).

1. Un proyecto GCP propio para `prod`, preparado con el mismo arranque.
2. Agregar `terraform/environments/prod.tfvars` y `prod.backend.hcl` (prefijo de estado propio).
3. Llamar a `_plan.yml` y `_apply.yml` con `environment: prod`; la concurrencia ya es por ambiente.

Pendiente: `subir`, `validar` y `destruir` apuntan hoy a `test` y habría que convertir el ambiente en un parámetro de entrada.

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
| S5 | No se entregan dominio ni certificado: certificado público de Google sobre `<ip>.nip.io` |

Las decisiones de diseño están en `openspec/changes/*/design.md`.

## Costo mensual estimado (us-central1)

| Concepto | USD |
|---|---|
| Regla de reenvío del balanceador | ~18 |
| 2 VM E2 2 vCPU / 4 GB | ~80 |
| Disco, almacenamiento, logs, secretos, registro | 5 a 20 |
| **Total** | **~103 a 118** (límite: 150) |

Es una estimación manual con precios de lista; no se calculó con una herramienta en el pipeline.

## Decisiones que conviene conocer

- **Contenedor opcional.** El proveedor no soporta contenedores: por defecto el servicio es un proceso nativo (`app_image = ""`). La imagen del portal es un extra para simular funcionamiento.
- **FUSE solo lectura.** `/app-pipe` se monta en lectura; las cargas van por la API porque FUSE no escribe en buckets con retención.
- **Retención sin candado** en pruebas (`lock_retention = false`), porque el candado es irreversible.

## Destrucción

Actions → `destruir`, desde `main`, escribiendo `DESTRUIR`. Quita la retención sin candado, borra los datos de prueba y destruye el ambiente. Conserva el estado y la federación; imágenes y secretos solo se borran si se marca la casilla.

## Evidencia del plan

[Ejecución reciente con el plan exitoso](https://github.com/dlaverdep15-hub/cordillera-infra/actions/runs/52219263426).

## Iteraciones

- Iteración 1, línea base: cambio `001-linea-base`, [pull request #1](https://github.com/dlaverdep15-hub/cordillera-infra/pull/1).
- Iteración 2, ciclo de vida a los 90 días y registro de accesos: cambio `002-archivado-y-auditoria`, [pull request #2](https://github.com/dlaverdep15-hub/cordillera-infra/pull/2), aparte, con la especificación confirmada antes del código y su plan comentado. Se cerró sin fusionar y su contenido llegó a `main` en el [#4](https://github.com/dlaverdep15-hub/cordillera-infra/pull/4). Como no había ambiente desplegado, su plan muestra la creación completa y no solo las diferencias. Por eso el cambio se repitió sobre el ambiente ya desplegado, en el [#20](https://github.com/dlaverdep15-hub/cordillera-infra/pull/20): ese plan muestra solo las diferencias y es el que vale como iteración 2.

## Ensayo de destrucción y reconstrucción (27 de diciembre de 2026)

| Paso | Resultado | Evidencia |
|---|---|---|
| `destruir` | 28 recursos borrados en unos 10 minutos | [ejecución](https://github.com/dlaverdep15-hub/cordillera-infra/actions/runs/52213722728) |
| `subir` desde cero (línea base) | Portal respondiendo a los 14 minutos | [ejecución](https://github.com/dlaverdep15-hub/cordillera-infra/actions/runs/52215205107) |
| Iteración 2 en un PR aparte | Plan con 5 por crear, 1 por cambiar, 0 por destruir | [PR #20](https://github.com/dlaverdep15-hub/cordillera-infra/pull/20) |
| Validación N1 a N8 | Los ocho cumplen; N6 con la excepción de revisión por un par | [ejecución](https://github.com/dlaverdep15-hub/cordillera-infra/actions/workflows/validar.yml) |

La corrida de la línea base termina en rojo porque N3 y N6 todavía no existían en ese punto.

## Qué quedó fuera o sin verificar

- Segunda persona revisora y aprobación de despliegues (ver gobierno).
- El pipeline usa una sola cuenta de servicio para plan y aplicación.
- Las dos VM están en la misma zona: no cubre la caída de una zona.
- WAF, CMEK, estimación de costo en el PR (Infracost) y drift programado.

## Declaración de uso de IA

Herramienta: Claude (Anthropic).

- Generó la especificación, el código, los pipelines y la documentación a partir de las necesidades y decisiones del autor.
- Corrigió los fallos que mostraron las ejecuciones: formato, shellcheck, hallazgos de los escáneres y permisos.
- El autor ejecutó en Cloud Shell la federación y los permisos, y decidió usar una sola identidad para los cuatro repositorios.
- Correcciones manuales del autor sobre el código: ninguna registrada hasta ahora.
