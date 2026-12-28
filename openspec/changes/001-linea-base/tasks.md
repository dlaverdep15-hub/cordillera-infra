## 1. Arranque

- [x] 1.1 Bootstrap: APIs, bucket de estado, federación OIDC, identidades, registro de artefactos. Verificar: `terraform apply` en `bootstrap/` termina sin errores.
- [x] 1.2 Script de certificado hacia Secret Manager. Verificar: existen dos secretos con una versión cada uno.

- [x] 1.3 Script único de arranque. Verificar: ejecutarlo dos veces sin errores.

## 2. Imagen del servidor

- [x] 2.1 Rol Ansible con servidor nativo `/health`, FUSE de solo lectura y soporte opcional de contenedor. Verificar: `ansible-lint` sin errores.
- [x] 2.2 Plantilla Packer. Verificar: el workflow publica una imagen y la VM arranca.

## 3. Infraestructura

- [x] 3.1 Red y firewall. Verificar: política Conftest de 8080 y 22.
- [x] 3.2 Bucket de comprobantes e IAM. Verificar: `terraform test` de retención y roles.
- [x] 3.3 Plantilla, MIG y autoreparación. Verificar: borrar la VM y cronometrar (≤ 5 min).
- [x] 3.4 Balanceador y TLS. Verificar: `curl -k https://<ip>/health` devuelve 200.

## 4. Entrega

- [x] 4.1 Workflows de calidad, seguridad, plan y apply. Verificar: enlace a una ejecución exitosa.
- [ ] 4.2 Políticas Conftest y Checkov. Verificar: un cambio inseguro de prueba falla.
- [ ] 4.3 Drift programado y destroy manual. Verificar: ejecución manual.

## 5. Documentación

- [x] 5.1 README con trazabilidad, costo, supuestos y uso de IA. Verificar: cada N tiene requisito, recurso y verificación.
