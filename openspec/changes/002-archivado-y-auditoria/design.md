## Context

Iteración 2 sobre la línea base. El plan debe mostrar solo las diferencias de esta propuesta.

Supuestos: los accesos a comprobantes de más de 90 días son raros; los registros se conservan 1 año.

## Goals / Non-Goals

**Goals:** abaratar el almacenamiento antiguo y dejar rastro de todo acceso.

**Non-Goals:** mover objetos a otro bucket ni escribir código propio para moverlos.

## Decisions

1. **Ciclo de vida nativo**, no una función. No hay código que operar ni identidad con permiso de borrado.
2. **COLDLINE.** Su permanencia mínima es de 90 días y los objetos se conservan 5 años. ARCHIVE queda como mejora si casi nunca se leen.
3. **Data Access audit logs + sink** hacia un bucket propio. Se excluye ese bucket del filtro para evitar un ciclo.

## Risks / Trade-offs

- COLDLINE cobra por recuperación: aceptable si las lecturas son raras.
- Los registros de acceso a datos tienen costo por volumen.
- La regla no se puede observar en minutos: para la demo se prepara un bucket aparte con `age = 1` más de un día antes.

## Migration Plan

Volver a aplicar `bootstrap/`, luego PR, plan y apply. Reversa: quitar la regla y el sink; los objetos ya cambiados siguen en COLDLINE.
