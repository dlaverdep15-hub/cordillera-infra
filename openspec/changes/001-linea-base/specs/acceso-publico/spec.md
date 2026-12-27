## ADDED Requirements

### Requirement: Dirección HTTPS única y estable
El servicio SHALL exponerse en una sola dirección IP estática por HTTPS (puerto 443) con TLS 1.2 como mínimo.

#### Scenario: Consulta de salud por HTTPS
- **WHEN** un cliente pide `https://<dominio>/health` contra la IP reservada
- **THEN** recibe HTTP 200

#### Scenario: La IP sobrevive al reemplazo del servidor
- **WHEN** se reemplaza la VM
- **THEN** la dirección IP pública no cambia

### Requirement: Servidor sin exposición a internet
La VM MUST NOT tener dirección IP pública, y el puerto 8080 MUST aceptar tráfico únicamente de los rangos del balanceador.

#### Scenario: Sin IP externa
- **WHEN** se describe la instancia
- **THEN** su interfaz de red no tiene `accessConfigs`

#### Scenario: Administración sin exposición
- **WHEN** un operador necesita entrar a la VM
- **THEN** lo hace por IAP con OS Login, y el puerto 22 solo admite el rango de IAP
