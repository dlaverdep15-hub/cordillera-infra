## ADDED Requirements

### Requirement: Sin pasos locales
La preparación del proyecto SHALL ejecutarse desde GitHub Actions con credenciales federadas y MUST NOT usar llaves.

#### Scenario: Permisos insuficientes
- **WHEN** la cuenta de servicio no tiene los permisos necesarios
- **THEN** el workflow falla antes de crear recursos e indica cómo concederlos
