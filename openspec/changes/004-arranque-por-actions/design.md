## Context

La cuenta de servicio y el proveedor OIDC ya existen y confían en este repositorio.

## Goals / Non-Goals

**Goals:** desplegar sin equipo local. **Non-Goals:** mínimo privilegio entre plan y apply.

## Decisions

1. Una sola identidad para todos los trabajos. Se pierde la separación plan/apply y se declara.
2. El identificador del proyecto se deriva del correo de la cuenta de servicio.

## Risks / Trade-offs

- Cualquier rama del repositorio puede asumir la identidad. Mitigación: solo colaboradores pueden crear ramas; los PR de forks no reciben secretos.
