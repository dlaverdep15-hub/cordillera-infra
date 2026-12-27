## ADDED Requirements

### Requirement: Lectura mínima de secretos
La identidad del servidor SHALL leer únicamente los dos secretos del portal y MUST NOT poder modificarlos.

#### Scenario: Otro secreto
- **WHEN** el servidor intenta leer la llave TLS
- **THEN** recibe 403
