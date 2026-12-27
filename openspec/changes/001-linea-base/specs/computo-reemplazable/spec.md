## ADDED Requirements

### Requirement: Servidor compatible con la restricción del proveedor
El servidor SHALL ser una VM Linux de 2 vCPU y 4 GB que atiende HTTP en el 8080 con `/health`, y por defecto SHALL ejecutar el servicio como proceso nativo, sin contenedores.

#### Scenario: Arranque por defecto
- **WHEN** `app_image` está vacío
- **THEN** `/health` responde desde una unidad systemd nativa

### Requirement: Reemplazo con interrupción de máximo 5 minutos
El sistema SHALL reemplazar un servidor no saludable de forma automática con una interrupción de 5 minutos o menos.

#### Scenario: Borrado de la instancia
- **WHEN** se elimina la VM del grupo
- **THEN** `/health` vuelve a responder 200 en 5 minutos o menos

#### Scenario: Cambio de imagen
- **WHEN** se aplica una nueva imagen dorada
- **THEN** la VM anterior se retira solo cuando la nueva está saludable
