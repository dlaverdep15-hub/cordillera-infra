## ADDED Requirements

### Requirement: Todo acceso queda registrado
El proyecto SHALL registrar las lecturas, escrituras y lecturas administrativas de Cloud Storage.

#### Scenario: Descarga de un comprobante
- **WHEN** una identidad lee un objeto
- **THEN** aparece una entrada de acceso a datos con identidad, objeto y hora

### Requirement: Registros conservados y protegidos
Los registros de acceso MUST exportarse a un bucket separado con retención de al menos 1 año, donde el servidor no tiene permisos.

#### Scenario: Borrado prematuro
- **WHEN** alguien intenta borrar un registro antes de un año
- **THEN** la retención lo impide
