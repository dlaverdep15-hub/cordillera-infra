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

Requisitos: proyecto GCP nuevo, `gcloud`, `gh`, Terraform 1.11 o superior.

**Atajo (pasos 1 a 3):** `PROJECT_ID=... BILLING_ACCOUNT=... bash bootstrap/arranque.sh`. Los ambientes y la protección de `main` ya están configurados en GitHub. A mano:

1. **Arranque.** Obtén el prefijo OIDC de cada repositorio:
   `gh api repos/OWNER/REPO/actions/oidc/customization/sub --jq .sub_claim_prefix`
   Luego, en `bootstrap/`: `terraform init && terraform apply -var project_id=... -var infra_sub_prefix=... -var portal_sub_prefix=...`
2. **Certificado.** `PROJECT_ID=... bash bootstrap/certificado.sh`
3. **GitHub.** Variables del repositorio: `GCP_PROJECT_ID`, `WIF_PROVIDER`, `TF_STATE_BUCKET`, `SA_PLAN`, `SA_APPLY`, `SA_IMAGE` (son las salidas del arranque). Ambientes `test` (con revisor obligatorio) e `image`, ambos limitados a `main`. Protege `main`: PR obligatorio con una aprobación.
4. **Imagen.** La primera vez constrúyela desde tu equipo, porque el workflow `imagen` solo aparece cuando ya está en `main`:
   `cd packer && packer init . && PKR_VAR_project_id=... packer build .`
   (requiere `gcloud auth application-default login` y Ansible). Luego usa el workflow. En ambos casos, actualiza `instance_image` por PR.
5. **Despliegue.** A demanda: Actions → `subir`, desde `main`. Fusionar no crea recursos.
6. **Lock files.** Descarga el artefacto `lock-files` de la primera ejecución y súbelo al repositorio.

Verificación: `subir` comprueba que sin certificado de cliente la conexión se rechaza y que con él `/health` responde 200. El certificado y la llave del cliente de prueba están en los secretos `cp-client-cert` y `cp-client-key`.

## Trazabilidad

| N | Requisito (OpenSpec) | Recurso | Verificación |
|---|---|---|---|
| N1 | acceso-publico: HTTPS única | `lb.tf` | workflow `subir` (mTLS) |
| N2 | acceso-publico: sin exposición | `compute.tf`, `network.tf` | `terraform test`, Conftest |
| N3 | almacenamiento: 5 años | `storage.tf` | `terraform test`; borrar la VM y leer |
| N4 | almacenamiento: no borrables | `storage.tf`, `iam.tf` | borrar desde la VM devuelve 403 |
| N5 | computo: reemplazo ≤ 5 min | MIG en `compute.tf` | borrar la instancia y cronometrar |
| N6 | entrega: revisión y auditoría | workflows, ambiente protegido | historial de PR y ejecuciones |
| N7 | entrega: reconstrucción < 1 h | bootstrap + pipeline | ensayo cronometrado |
| N8 | control-costo | etiquetas, tamaños | estimación, Conftest |

## Supuestos

Ver `openspec/changes/001-linea-base/design.md` (S1 a S5).

## Costo mensual estimado (us-central1)

| Concepto | USD |
|---|---|
| Regla de reenvío del balanceador | ~18 |
| VM E2 2 vCPU / 4 GB | ~40 |
| Disco, almacenamiento, logs, secretos, registro | 5 a 20 |
| **Total** | **~63 a 78** (límite: 150) |

Es una estimación manual; confírmala con la calculadora de precios antes de entregar.

## Decisiones que conviene conocer

- **Contenedor opcional.** El proveedor no soporta contenedores: por defecto el servicio es un proceso nativo (`app_image = ""`). La imagen del portal es un extra para simular funcionamiento.
- **FUSE solo lectura.** `/app-pipe` se monta en lectura; las cargas van por la API porque FUSE no escribe en buckets con retención.
- **Retención sin candado** en pruebas (`lock_retention = false`), porque el candado es irreversible.

## Destrucción

Actions → `destruir`, desde `main`, escribiendo `DESTRUIR`. Quita la retención sin candado, borra los datos de prueba y destruye el ambiente. Conserva el estado y la federación; imágenes y certificados solo se borran si se marca la casilla.

## Qué quedó fuera

Archivado a clase económica y registro de accesos (iteración 2); multizona; dominio y certificado gestionado; WAF; CMEK; Infracost.

## Declaración de uso de IA

La especificación, el código y esta documentación se generaron con Claude (Anthropic) a partir de las decisiones del autor. El autor debe revisar, ejecutar y poder explicar cada línea.

## Requisitos adicionales (cambio 005)

| Requisito | Especificación | Código |
|---|---|---|
| Dominio `pipelaverde.platfform.loc` | `005/specs/certificado` | `bootstrap/certificado.sh`, `bootstrap/validar-certificado.sh` |
| Montaje `/auditoria-pipe` (solo lectura) | `005/specs/montajes` | `ansible/roles/server/`, `terraform/audit.tf` |
| Checkov, Trivy, KICS y secretos, con bloqueo | `005/specs/escaneo-seguridad` | `.github/workflows/_security.yml` |

## Probar desde un navegador

`subir` publica `https://<ip>.nip.io` (certificado de Google) y deja la URL en el resumen de la ejecución. Usuario `demo`; la contraseña se lee con `gcloud secrets versions access latest --secret cp-portal-demo-password`.

`pipelaverde.platfform.loc` es la entrada entre sistemas: `.loc` no es un dominio público y exige certificado de cliente.
