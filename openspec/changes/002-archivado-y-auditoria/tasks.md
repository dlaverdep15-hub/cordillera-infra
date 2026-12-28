## 1. Archivado

- [x] 1.1 Regla de ciclo de vida parametrizada. Verificar: `terraform test`.

## 2. Auditoría

- [x] 2.1 Permisos de logging en el arranque. Verificar: el plan no falla por permisos.
- [x] 2.2 Audit config, bucket de auditoría y sink. Verificar: descargar un objeto y encontrar el registro.

## 3. Evidencia

- [x] 3.1 El plan muestra solo los cambios de esta iteración. Verificar: revisar el plan del PR. Comprobado en el plan del PR #20: 5 por crear, 1 por cambiar, 0 por destruir.
