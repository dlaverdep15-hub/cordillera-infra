## ADDED Requirements

### Requirement: Evidencia de carga y auditoría
El flujo `evidencia` SHALL listar los últimos comprobantes del bucket y sus registros de acceso, tomados de Cloud Logging o del bucket de auditoría, y SHALL omitir direcciones IP y contenido de los archivos (N6).

#### Scenario: Registro aún no disponible
- **WHEN** ninguna de las dos fuentes entrega el registro
- **THEN** el flujo lo declara como no verificado y explica la causa

### Requirement: Cargas por usuario en la auditoría
El destino de auditoría SHALL recibir el log `cordillera-cargas`, y `evidencia` SHALL mostrar de cada carga el usuario, el nombre original, el objeto y la huella, además de los cambios hechos por cuentas distintas de la VM (N6).

#### Scenario: Cambio manual
- **WHEN** una persona crea, borra o modifica un comprobante con gcloud
- **THEN** `evidencia` muestra la operación y el correo de quien la hizo
