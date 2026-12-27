## ADDED Requirements

### Requirement: Evidencia de carga y auditoría
El flujo `evidencia` SHALL listar los últimos comprobantes del bucket y sus registros de acceso, tomados de Cloud Logging o del bucket de auditoría, y SHALL omitir direcciones IP y contenido de los archivos (N6).

#### Scenario: Registro aún no disponible
- **WHEN** ninguna de las dos fuentes entrega el registro
- **THEN** el flujo lo declara como no verificado y explica la causa
