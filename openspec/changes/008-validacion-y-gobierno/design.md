## Decisiones
- La regla de una aprobación en `main` se mantiene. Con una sola persona, el administrador la omite; se declara como excepción y N6 queda cumplida solo en la parte de rastro auditable.
- El borrado se intenta con la identidad del pipeline, que tiene más privilegios que la VM.
- La prueba de reemplazo elimina la instancia: produce una interrupción breve en el ambiente de pruebas.
- El objeto de prueba es sintético y se borra con `destruir`.
- Se retira la aprobación por ambiente en `apply` y `destruir`: quien aprobaría es la misma persona que lanza. Se conservan la ejecución manual desde `main`, el plan revisado y la confirmación escrita de `destruir`.
