# Gobierno de cambios y despliegues

## Modelo para un equipo

Los grupos son equipos de una organización de GitHub.

| Grupo | Aprueba | Cómo se exige |
|---|---|---|
| `plataforma-revisores` | Pull requests de Terraform, Ansible, Packer y pipelines | `CODEOWNERS` y regla de `main` con revisión de propietarios |
| `seguridad` | Cambios en `policy/`, `bootstrap/`, IAM y excepciones de escáneres | `CODEOWNERS` |
| `plataforma-aprobadores` | `apply` y `destruir` | Ambiente de GitHub con revisores obligatorios y sin autoaprobación |

`CODEOWNERS` propuesto:

```
*            @ORG/plataforma-revisores
/policy/     @ORG/seguridad
/bootstrap/  @ORG/seguridad
**/iam.tf    @ORG/seguridad
```

Para activarlo:

1. Mover el repositorio a una organización y crear los tres equipos.
2. Agregar `.github/CODEOWNERS`.
3. En la regla de `main`: una aprobación, revisión de propietarios, comprobaciones obligatorias y aplicada también a administradores.
4. En el ambiente `test`: revisores `plataforma-aprobadores`, "Prevent self-review" y solo la rama `main`. Volver a declarar `environment:` en `_apply.yml` y `destruir.yml`.

## Estado en este caso

Lo desarrolla una sola persona en una cuenta personal, sin equipos. La regla de `main` pide una aprobación, el administrador la omite, y `apply` y `destruir` no piden aprobación. Quedan como rastro el pull request, las comprobaciones, las ejecuciones y el registro de accesos.
