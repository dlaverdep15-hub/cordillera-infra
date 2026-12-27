## ADDED Requirements

### Requirement: Certificado de cliente obligatorio
El balanceador MUST rechazar toda conexión HTTPS cuyo certificado de cliente falte o no lo haya emitido la CA del ambiente (N2).

#### Scenario: Sin certificado
- **WHEN** un cliente llama a `/health` sin certificado
- **THEN** la conexión se rechaza

#### Scenario: Certificado válido
- **WHEN** el cliente presenta el certificado emitido por la CA
- **THEN** recibe HTTP 200

### Requirement: Llave de la CA no persistida
La llave privada de la CA MUST NOT guardarse en el repositorio, el estado ni Secret Manager.

#### Scenario: Revisión de secretos
- **WHEN** se listan los secretos del proyecto
- **THEN** no existe ninguno con la llave de la CA
