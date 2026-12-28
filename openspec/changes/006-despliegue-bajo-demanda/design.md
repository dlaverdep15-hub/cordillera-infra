## Context


## Decisions

- Trust config de Certificate Manager y ServerTlsPolicy con `REJECT_INVALID` en el proxy HTTPS (N2, N6).
- La llave de la CA se descarta tras firmar: rotar significa emitir CA y cliente nuevos.
- `destruir` quita la retención sin candado antes de vaciar. Con candado se detiene: es irreversible (N4).
- Se conservan el bucket de estado, la federación y, salvo que se pida, imágenes y secretos.

## Risks / Trade-offs

- Destruir borra comprobantes de prueba: solo manual, solo `test`, con la palabra `DESTRUIR`.
