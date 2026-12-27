## ADDED Requirements

### Requirement: Montaje de auditoría
El servidor SHALL montar el bucket de auditoría en `/auditoria-pipe` y MUST NOT poder escribir ni borrar en él.

#### Scenario: Intento de borrado
- **WHEN** un proceso del servidor borra un archivo de `/auditoria-pipe`
- **THEN** la operación falla
