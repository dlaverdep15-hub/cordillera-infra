## ADDED Requirements

### Requirement: Validación automática del ambiente
El flujo `validar` SHALL comprobar sobre el ambiente desplegado las necesidades N1 a N8 y SHALL publicar una tabla con CUMPLE, FALLA o NO VERIFICADO por comprobación (N1, N2, N3, N4, N5, N6, N7, N8). Cualquier FALLA hace fallar el flujo.

#### Scenario: Comprobante protegido
- **WHEN** el pipeline intenta borrar la versión de un objeto recién cargado en el bucket de comprobantes
- **THEN** el borrado es rechazado por la retención y la versión sigue existiendo

#### Scenario: Reemplazo del servidor
- **WHEN** el flujo elimina la instancia
- **THEN** otra instancia responde y el servicio no está caído más de 300 segundos

#### Scenario: Comprobación sin permiso
- **WHEN** la identidad del pipeline no puede leer un dato
- **THEN** la fila queda como NO VERIFICADO y nunca como CUMPLE

### Requirement: Gobierno de cambios declarado
La documentación SHALL describir el control exigido para `main` y SHALL declarar la excepción mientras exista una sola persona (N6).

#### Scenario: Fusión sin segundo revisor
- **WHEN** el administrador fusiona sin aprobación de otra persona
- **THEN** el README lo declara como excepción e indica cómo se cierra
