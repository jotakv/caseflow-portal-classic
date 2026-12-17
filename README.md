# CaseFlow Classic

Portal ciudadano tradicional de Microsoft Power Pages: Liquid, HTML5 y una hoja CSS, en español. La implementación es de consulta y utiliza FetchXML en el servidor.

**Estado:** código fuente implementado; pendiente de vinculación a un sitio clásico real y validación de Power Pages. Este repositorio no es todavía una exportación importable de un entorno. No contiene credenciales ni un proceso de despliegue.

| URL | Página | Acceso |
| --- | --- | --- |
| `/` | Inicio | Público |
| `/my-cases/?page=1` | Mis expedientes | CF External Applicant |
| `/case-details/?id=GUID` | Detalle del expediente | CF External Applicant |

## Implementación

- Cinco Web Templates: CF Layout, CF Home, CF My Cases, CF Case Details y CF Status Label.
- Tres Page Templates de tipo Web Template. Cada página extiende CF Layout y controla la respuesta HTML completa.
- Páginas raíz y contenido localizado `es-ES`, Site Marker Home y Web File `caseflow.css`.
- Dos reglas nativas Restrict Read y dos permisos de tabla de solo lectura.
- Filtro obligatorio por el contacto autenticado; GUID validado antes del detalle.
- Paginación de diez registros; fecha `dd/MM/yyyy`; mensajes genéricos y HTML escapado.
- Un único mapa de estados, con preferencia por etiquetas Choice españolas aprobadas para uso público.

El rol CF External Applicant tiene `authenticatedusersrole: false`: este campo significa «rol predeterminado para todas las personas autenticadas», no «rol apto para autenticación». La asignación debe ser explícita.

## Organización

`.powerpages-site/` contiene `web-templates/`, `page-templates/`, `web-pages/`, `web-roles/`, `webpage-rules/`, `table-permissions/`, `web-files/`, `site-languages/`, `publishing-states/`, `sitemarkers/`, `site-settings/` y `website.yml`.

Se utiliza el formato Git YAML sin prefijos observado en el repositorio de referencia; se conservan los nombres M:N `adx_*_webrole`. Los prefijos del archivo, por sí solos, no identifican el modelo de datos.

## Validación de fuentes

El workflow de GitHub ejecuta `ruby tests/validate.rb`. Sus dependencias son exclusivamente de validación y no forman parte del sitio:

```bash
gem install --user-install strscan --version 3.2.0 --no-document
gem install --user-install liquid --version 5.14.1 --no-document
gem install --user-install rexml --version 3.4.4 --no-document
ruby tests/validate.rb
```

Comprueba relaciones YAML, privilegios, columnas FetchXML, escape, arquitectura y parámetros adversarios usando los fragmentos Liquid reales. El parser Shopify Liquid no sustituye al motor Power Pages: los tags nativos se reconocen para revisión sintáctica y no se ejecutan.

`ruby tests/validate.rb --require-bound-language` debe fallar mientras falte el `portallanguageid` español verificado. Superar ese control en el futuro tampoco certifica el resto de requisitos de entorno.

## Documentación

- [IMPLEMENTATION_REPORT.md](docs/IMPLEMENTATION_REPORT.md): entrega, auditoría y conflictos con la referencia.
- [METADATA_EVIDENCE.md](docs/METADATA_EVIDENCE.md): procedencia de campos, valores y decisiones.
- [SECURITY.md](docs/SECURITY.md): permisos y asignación del rol.
- [ENVIRONMENT_HANDOFF.md](docs/ENVIRONMENT_HANDOFF.md): TODOs y comprobaciones previas a cualquier uso real.
- [VALIDATION.md](docs/VALIDATION.md): alcance de las pruebas y matriz de aceptación pendiente.

No se ejecutan PAC CLI, conexiones de Power Platform, modificaciones de esquema ni publicación del sitio.
