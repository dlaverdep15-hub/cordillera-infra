## ADDED Requirements

### Requirement: Clase económica después de 90 días
Los comprobantes con más de 90 días SHALL pasar de STANDARD a COLDLINE sin intervención y sin cambiar de nombre ni de bucket.

#### Scenario: Objeto antiguo
- **WHEN** un objeto STANDARD cumple 90 días
- **THEN** el ciclo de vida lo cambia a COLDLINE

#### Scenario: Inmutabilidad intacta
- **WHEN** un objeto cambia de clase
- **THEN** la retención de 5 años sigue vigente
