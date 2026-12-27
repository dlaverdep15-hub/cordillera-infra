## Context

Los secretos se crean en el arranque para que sobrevivan a la reconstrucción del ambiente.

## Goals / Non-Goals

**Goals:** mínimo privilegio. **Non-Goals:** rotación.

## Decisions

1. Los valores se cargan con `scripts/crear_usuario.py` del portal, nunca por Terraform, para que no lleguen al estado.
2. La identidad de apply administra IAM solo de esos dos secretos.

## Risks / Trade-offs

- Requiere volver a aplicar el arranque.
