## Context

Caso técnico con datos ficticios. Un solo ambiente (`test`) en `us-central1`, preparado para sumar otro.

Supuestos (huecos del enunciado):

| # | Supuesto |
|---|---|
| S1 | Tráfico bajo: menos de 10.000 comprobantes al día |
| S2 | PDF promedio de 200 KB; menos de 60 GB nuevos al mes |
| S3 | Egreso menor a 20 GB al mes |
| S4 | No se tolera perder comprobantes ya confirmados; la caché local sí es desechable |
| S5 | No se entregan dominio ni certificado: certificado autofirmado para un dominio `pipelaverde.platfform.loc`, que no está publicado en DNS |

## Goals / Non-Goals

**Goals:** cumplir N1 a N8 con el menor número de piezas.

**Non-Goals:** alta disponibilidad multizona o multirregión; dominio público; WAF; archivado y auditoría de accesos (iteración 2).

## Decisions

1. **GCP.** Balanceador global, IAP y Private Google Access permiten una VM sin IP pública y sin NAT en ejecución. Alternativa: AWS con ALB, ASG y S3 Object Lock, más costosa en NAT o endpoints.
2. **MIG zonal de tamaño 1** con autoreparación y `max_surge=1`. Alternativa: VM suelta, que no cumple N5 sin intervención manual.
3. **Imagen dorada (Packer + Ansible).** El arranque no descarga paquetes, así el reemplazo es rápido y la VM no necesita salida a internet. La VM de construcción sí la necesita, temporalmente.
4. **Retención + versionado + IAM sin borrado.** La retención protege contra borrado; el versionado conserva sobrescrituras; IAM evita que el servidor lo intente. El candado de retención (`lock_retention`) queda en `false` en pruebas porque es irreversible.
5. **TLS autofirmado.** El bootstrap genera certificado y llave y los guarda en Secret Manager. El balanceador no lee Secret Manager: Terraform lee la llave como valor efímero y la envía con `private_key_wo`, sin dejarla en el estado.
6. **Contenedor opcional.** El enunciado dice que el proveedor no soporta contenedores, así que el modo por defecto es nativo. `app_image` es un extra del autor para simular el portal y no representa el software del proveedor.
7. **Plan sin bloqueo (`-lock=false`)** para que la identidad de plan sea de solo lectura. El apply sí bloquea.
8. **Sujetos OIDC exactos**, con el formato inmutable que GitHub usa en repositorios nuevos (`repo:dueño@id/repo@id:...`).

## Risks / Trade-offs

- Una sola zona: la caída de la zona detiene el servicio. Mitigación: MIG regional en un ambiente productivo.
- Certificado autofirmado: el navegador advierte. Mitigación: certificado gestionado cuando exista dominio.
- `private_key_wo` con valores efímeros tiene un reporte de fallo en el proveedor. Mitigación: probarlo en el primer plan; si falla, usar data source y declarar que la llave queda en el estado cifrado.
- Una persona sola no puede aprobar su propio PR. Mitigación: pedir un revisor o declarar la excepción en el README.

## Migration Plan

1. Bootstrap (una vez). 2. Construir imagen. 3. PR, plan, aprobación, apply. Reversa: volver a la imagen anterior y aplicar. Destrucción: workflow manual con aprobación.

## Open Questions

- Quién revisa los PR (N6).
