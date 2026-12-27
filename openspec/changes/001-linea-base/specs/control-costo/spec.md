## ADDED Requirements

### Requirement: Presupuesto del ambiente inicial
El ambiente inicial SHALL costar como máximo USD 150 al mes según la estimación documentada.

#### Scenario: Estimación
- **WHEN** se revisa la estimación del README
- **THEN** el total mensual es igual o menor a USD 150

### Requirement: Etiquetas de costo
Todo recurso que admita etiquetas MUST tener `proyecto`, `ambiente`, `centro_costo` y `administrado_por`.

#### Scenario: Plan sin etiquetas
- **WHEN** un plan incluye un bucket sin las etiquetas obligatorias
- **THEN** la política Conftest falla el pipeline
