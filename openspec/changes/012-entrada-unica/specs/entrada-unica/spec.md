## ADDED Requirements

### Requirement: Una sola dirección HTTPS
El sistema SHALL exponer una única dirección IP estática con HTTPS y certificado de una autoridad reconocida (N1), y MUST NOT tener otra regla de reenvío.

#### Scenario: Comercio desde un navegador
- **WHEN** abre la dirección
- **THEN** ve el ingreso sin advertencias de certificado

#### Scenario: Reemplazo del servidor
- **WHEN** se reemplaza una instancia
- **THEN** la dirección no cambia
