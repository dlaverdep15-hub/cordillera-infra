## ADDED Requirements

### Requirement: Comprobantes independientes del servidor
Los comprobantes SHALL guardarse en almacenamiento de objetos y conservarse al menos 5 años.

#### Scenario: Pérdida del servidor
- **WHEN** se elimina la VM y el grupo crea otra
- **THEN** los comprobantes cargados antes siguen disponibles

### Requirement: Comprobantes no borrables ni sobrescribibles por error
El bucket MUST tener una política de retención de 5 años y versionado, y la identidad del servidor MUST NOT tener permiso para borrar ni sobrescribir objetos.

#### Scenario: Borrado desde el servidor
- **WHEN** la identidad de la VM intenta borrar un comprobante
- **THEN** la operación falla con 403

#### Scenario: Borrado de una versión retenida por un administrador
- **WHEN** un administrador intenta borrar una versión antes de cumplir la retención
- **THEN** la operación falla por la política de retención

### Requirement: Sin acceso público a los datos
El bucket MUST impedir el acceso público y usar control de acceso uniforme.

#### Scenario: Lectura anónima
- **WHEN** se pide un objeto sin credenciales
- **THEN** la respuesta es 401 o 403
