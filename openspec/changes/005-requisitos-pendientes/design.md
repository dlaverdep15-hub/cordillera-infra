## Context

Requisitos del autor que quedaron sin implementar.

## Goals / Non-Goals

**Goals:** cubrirlos sin ampliar el alcance. **Non-Goals:** escritura en los montajes.

## Decisions

1. `/auditoria-pipe` de solo lectura: el bucket tiene retención, y el servidor no debe poder alterar su propia evidencia.
2. KICS se ejecuta sin red y Trivy se verifica por suma, por los incidentes de cadena de suministro de 2026 en ambos.

## Risks / Trade-offs

- Que el servidor de aplicación lea la auditoría amplía lo que ve un atacante que lo controle. En producción la lectura sería desde otra identidad.
