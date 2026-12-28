## 1. TLS mutuo

- [x] 1.1 CA y certificado de cliente de prueba. Verificar: los secretos de CA y cliente tienen una versión.
- [x] 1.2 Trust config y política en el balanceador. Verificar: el plan crea la configuración de confianza y la política.
- [x] 1.3 Verificar rechazo sin certificado y 200 con él. Verificar: `subir` en verde.

## 2. Bajo demanda

- [x] 2.1 Workflow `subir`. Verificar: una ejecución de `subir` en verde.
- [ ] 2.2 Workflow `destruir`. Verificar: una ejecución de `destruir` en verde.
- [ ] 2.3 Verificar una subida y una destrucción reales. Verificar: ambas ejecuciones quedan enlazadas.
