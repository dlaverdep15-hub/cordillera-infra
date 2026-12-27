## ADDED Requirements

### Requirement: Cambios revisados y auditables
Todo cambio de infraestructura SHALL pasar por un pull request con validación, escaneo y plan visibles, y el apply MUST ejecutarse solo desde `main`, lanzado a mano y sin aprobación adicional (una sola persona), usando el mismo archivo de plan revisado.

#### Scenario: Pull request con un hallazgo alto
- **WHEN** el escáner o las políticas detectan un hallazgo bloqueante
- **THEN** el pipeline falla y no genera un apply

### Requirement: Sin llaves de larga duración
El pipeline MUST autenticarse por OIDC con identidades separadas para plan y apply.

#### Scenario: Identidad de plan intenta modificar
- **WHEN** la identidad de plan intenta crear un recurso
- **THEN** la nube lo rechaza por falta de permisos

### Requirement: Reconstrucción en menos de una hora
Un ambiente completo SHALL poder recrearse desde el repositorio en menos de 60 minutos con pasos documentados.

#### Scenario: Reconstrucción
- **WHEN** se ejecutan los pasos del README sobre un proyecto vacío
- **THEN** `/health` responde por HTTPS antes de 60 minutos

### Requirement: Segundo ambiente sin duplicar código
Un ambiente adicional SHALL requerir únicamente un archivo de variables y uno de backend.

#### Scenario: Agregar producción
- **WHEN** se crean `prod.tfvars` y `prod.backend.hcl`
- **THEN** el mismo código genera el plan de producción
