## ADDED Requirements

### Requirement: Subida manual
El ambiente SHALL crearse únicamente al lanzar el workflow `subir` desde `main`, que aplica el plan generado en esa misma ejecución (N6, N7).

#### Scenario: Fusión a main
- **WHEN** se fusiona un pull request
- **THEN** no se crea ni modifica ningún recurso

### Requirement: Destrucción confirmada
El workflow `destruir` MUST ejecutarse solo a mano, desde `main`, escribiendo `DESTRUIR`, y SHALL eliminar los recursos de Terraform del ambiente (N8).

#### Scenario: Confirmación errada
- **WHEN** la confirmación no coincide
- **THEN** no se borra nada

#### Scenario: Retención bloqueada
- **WHEN** un bucket tiene la retención con candado
- **THEN** el workflow se detiene antes de borrar
