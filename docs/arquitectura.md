# Arquitectura de la iteración 1

```mermaid
flowchart LR
  U[Usuario] -->|HTTPS 443| LB[Balanceador de aplicaciones global<br/>IP estática, TLS 1.2+]
  subgraph VPC[VPC cp-test, subred privada]
    VM[VM sin IP pública<br/>MIG zonal de 1<br/>:8080 /health]
  end
  LB -->|HTTP 8080, solo rangos del LB| VM
  OP[Operador] -->|IAP + OS Login| VM
  VM -->|Private Google Access<br/>crear y leer| B[(Bucket de comprobantes<br/>retención 5 años + versiones)]
  VM -.pull opcional.-> AR[Artifact Registry]
  SM[Secret Manager<br/>certificado y llave] -.lectura al aplicar.-> LB
  GH[GitHub Actions] -->|OIDC: plan / apply / imagen| GCP[API de GCP]
  GCP --> S[(Estado remoto en GCS)]
```
