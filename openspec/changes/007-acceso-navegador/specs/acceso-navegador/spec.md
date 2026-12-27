## ADDED Requirements

### Requirement: Acceso desde un navegador
Con el portal desplegado, el sistema SHALL ofrecer una URL HTTPS pública con certificado de una autoridad reconocida, utilizable sin instalar nada (N1).

#### Scenario: Persona prueba el portal
- **WHEN** abre la URL, ingresa con el usuario de demostración y sube un PDF
- **THEN** el archivo queda en el bucket de comprobantes

#### Scenario: Sin sesión
- **WHEN** alguien pide `/` sin haber ingresado
- **THEN** es redirigido a `/login`

### Requirement: Entrada entre sistemas intacta
La entrada `pipelaverde.platfform.loc` MUST seguir exigiendo certificado de cliente.

#### Scenario: Sin certificado
- **WHEN** un sistema llama sin certificado
- **THEN** la conexión se rechaza
