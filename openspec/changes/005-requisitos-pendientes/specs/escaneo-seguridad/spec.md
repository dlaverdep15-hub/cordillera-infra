## ADDED Requirements

### Requirement: Escaneo en capas
El pipeline SHALL ejecutar Checkov, Trivy, KICS y Gitleaks, y MUST fallar ante un hallazgo alto o crítico sin justificación.

#### Scenario: Puerto abierto
- **WHEN** un cambio introduce un hallazgo alto
- **THEN** el pipeline falla y no hay plan

### Requirement: Escáneres verificados
Cada escáner MUST fijarse por versión y verificarse, y SHALL ejecutarse sin credenciales de nube.

#### Scenario: Artefacto alterado
- **WHEN** la suma del archivo descargado no coincide
- **THEN** el trabajo falla antes de ejecutarlo
