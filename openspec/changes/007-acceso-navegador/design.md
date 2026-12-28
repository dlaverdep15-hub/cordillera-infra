## Context

Un navegador solo confía en certificados de autoridades públicas, y no se entregó un dominio propio.

## Decisions

- IP estática, proxy y certificado administrado sobre el mismo backend. La VM sigue sin IP pública (N2).
- La regla existe solo si hay portal, que exige sesión en todo salvo `/health` y `/login`.
- Contraseña de demostración generada al azar y guardada en Secret Manager; nunca en el repositorio ni en el registro.

## Risks / Trade-offs

- Cualquiera en internet puede ver la página de ingreso. Se limita con bloqueo por intentos; destruir al terminar.
- El certificado administrado puede tardar hasta una hora. `nip.io` es un servicio de terceros.
