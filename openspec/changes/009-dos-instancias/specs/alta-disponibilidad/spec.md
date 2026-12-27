## ADDED Requirements

### Requirement: Dos instancias en servicio
El grupo SHALL mantener dos instancias de 2 vCPU y 4 GB sin IP pública detrás del balanceador (N5).

#### Scenario: Pérdida de una instancia
- **WHEN** se elimina una de las dos instancias
- **THEN** el servicio acumula como máximo 300 segundos sin responder y el grupo vuelve a tener dos instancias saludables
