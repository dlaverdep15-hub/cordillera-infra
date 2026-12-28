# Arquitectura

![Arquitectura en Google Cloud: recorrido de una carga](arquitectura.png)

Colores: azul, tráfico; ámbar, el PDF; rosa, el rastro de auditoría.

Estado de la solución tras los cambios 001 a 010 de `openspec/`.

## Tráfico y datos

```mermaid
flowchart LR
  P[Comercio en un navegador] -->|HTTPS 443| LBW[Balanceador<br/>IP estática y certificado de Google]
  LBW --> BS[Backend y chequeo /health]
  subgraph VPC[VPC privada]
    VM[VM sin IP pública<br/>grupo administrado de 2<br/>:8080]
  end
  BS -->|HTTP 8080, solo rangos del balanceador| VM
  OP[Operador] -->|IAP y OS Login| VM
  VM -->|Private Google Access<br/>crear y leer| B[(Comprobantes<br/>versiones, retención 5 años<br/>Coldline a los 90 días)]
  B -.accesos.-> SINK[Sink de logs]
  SINK --> A[(Bucket de auditoría)]
  A -->|solo lectura en /auditoria-pipe| VM
  B -->|solo lectura en /app-pipe| VM
  SM[Secret Manager] -.credenciales del portal.-> VM
  AR[Artifact Registry] -.imagen del portal, opcional.-> VM
```

## Cómo llega cada cambio

```mermaid
flowchart LR
  S[Especificación OpenSpec] --> PR[Pull request]
  PR --> V[Validar SDD, calidad y seguridad]
  V --> PL[Plan y políticas]
  PL --> R[Aprobación por grupo y fusión a main]
  R --> U[subir, manual]
  U --> E[Ambiente en GCP]
  E --> VA[validar: N1 a N8]
  E --> D[destruir, manual y con confirmación]
  U -.OIDC sin llaves.-> E
  E --- ST[(Estado remoto en GCS)]
```

Un segundo ambiente se agrega con otro `.tfvars` y otro `.backend.hcl` en `terraform/environments/`, sin duplicar código.

Quién aprueba los cambios y los despliegues: `gobierno.md`.
