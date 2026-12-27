## ADDED Requirements

### Requirement: Certificado del dominio pedido
El certificado autofirmado SHALL cubrir `pipelaverde.platfform.loc`, usar RSA de al menos 2048 bits y MUST validarse antes de usarse.

#### Scenario: Certificado por vencer
- **WHEN** le quedan menos de 30 días
- **THEN** la validación falla
