# Informe de implementación — CaseFlow Classic

Fecha: 17 de diciembre de 2026.

## Resultado

Se implementa un portal clásico de consulta mediante Liquid + HTML5 + CSS3 en `jotakv/caseflow-portal-classic`, rama `feature/native-power-pages-classic`. El sitio consta de Inicio, Mis expedientes y Detalle del expediente. Los dos últimos requieren el rol CF External Applicant y consultan los registros vinculados a `user.id`.

Confianza alta en la revisión de fuentes y en las convenciones documentadas; validación de ejecución en Power Pages pendiente. No se afirma que el sitio esté desplegado, publicado, probado con contactos reales o listo para importar sin vincularlo a un sitio.

## Entrega y comprobación

- [Pull Request #1](https://github.com/jotakv/caseflow-portal-classic/pull/1), dirigida a main.
- 45 archivos modificados o creados; implementación y documentación confirmadas en la rama dedicada.
- 17 grupos de comprobación superados en [GitHub Actions](https://github.com/jotakv/caseflow-portal-classic/actions/runs/50149891517), sobre el commit de fuentes `caa4767d72c58c8c158fd5e0b492431b409fcf34`.
- Relectura a través de GitHub de las cinco plantillas, los dos permisos y las dos reglas: contenido confirmado.
- Sin cambios en la rama principal, en la referencia o en ningún entorno de Power Platform.

## Auditoría inicial

- Destino: rama `main`, commit `a1eb27c7571bce2accb1678d8cf12caf82198b32`. Solo existía README.md, de 25 bytes.
- Referencia de solo lectura: `jotakv/caseflow-portal`, `master`, commit `ec7ac1b4180517e63f5742c1513442357ea33dbc`.
- No había AGENTS.md en ninguno de los árboles inspeccionados.
- No se encontraron permisos o recursos preexistentes en el destino que hubiera que eliminar o reconciliar.
- Se leyeron los tipos Dataverse, constantes de estado, textos españoles y muestras de metadatos de la referencia. Su README declara una SPA de demostración sin conexión real a Dataverse.

## Archivos y comportamiento

| Recurso | Implementación |
| --- | --- |
| CF Layout | Documento HTML completo, navegación, autenticación nativa, salto al contenido y pie |
| CF Home | Bienvenida pública; no consulta datos |
| CF My Cases | FetchXML Contact-filtered, diez filas por página y tabla accesible |
| CF Case Details | Validación GUID, filtro por ID y contacto, definición semántica y respuesta genérica |
| CF Status Label | Única correspondencia de estados; doce valores pendientes de confirmar |
| Page Templates | Tres referencias a Web Templates; header/footer del shell deshabilitados para evitar documentos anidados |
| Web Pages | Tres páginas raíz y tres contenidos es-ES |
| Seguridad | Rol explícito, dos reglas Restrict Read y dos Table Permissions de solo lectura |
| CSS | Un Web File propio, sin frameworks ni recursos externos |
| CI | Validación de fuentes sin credenciales, despliegue o acceso a entornos |

## Conflictos detectados en la referencia

| Evidencia de la referencia | Conflicto con el sitio clásico | Decisión aplicada |
| --- | --- | --- |
| React, `src/App.tsx`, componentes y páginas JSX | Frontend cliente | Se escriben Web Templates nuevos |
| `vite.config.ts`, `package.json`, `package-lock.json` | Compilación y dependencias de SPA | No se incluyen |
| TypeScript y `tsconfig.json` | Lenguaje frontend excluido | Solo Liquid/HTML/CSS en el sitio |
| Rutas `/requests` y `/requests/:id` | Enrutado SPA | Páginas nativas `/my-cases/` y `/case-details/` |
| `src/data/mockData.ts` y servicio en memoria | Datos ficticios | Consultas FetchXML en servidor |
| Web Files `index-BxBUF8oF.js`, `index-DDnSp5dN.css`, `index.html` | Bundle de code-site | No se copian |
| Archivo `CodeSite-Enabled.sitesetting.yml`, nombre `CodeSite/Enabled`, valor true | Activación de code-site | Ausente en el destino |
| `powerpages.config.json` y `source-files/` | Configuración/source de SPA | Ausentes |
| Flujo de nueva solicitud/borrador | Escrituras fuera del alcance | No hay formularios ni acciones de escritura |
| Tipos de referencia con columnas adicionales de `al_requesttype` | Proyección más amplia que la autorizada | Solo se selecciona `al_name` del tipo |
| Servicio propuesto basado en Web API | Consulta cliente | No se añaden ajustes Webapi/* |
| Website y idioma ingleses de la referencia | Identidad de otro sitio e idioma | IDs de fuente nuevos; vinculación española pendiente |

No se modificó ni se eliminó ningún archivo de la referencia.

## Decisiones conservadoras y límites

1. **Identidad del sitio:** los GUID de los recursos nuevos son identidades de fuente, no IDs descubiertos en un entorno. `website.yml` requiere reconciliación con un sitio clásico verificado. El identificador de Portal Language español se omite deliberadamente, con TODO, porque ninguno de los repositorios aporta ese dato.
2. **Relación del tipo:** la referencia identifica `al_requesttypeid` como clave de tipo y el lookup de la solicitud. Se utiliza un enlace exterior sobre esa clave; solo se proyecta el nombre. La verificación contra el esquema real permanece pendiente.
3. **Estados:** únicamente Draft está confirmado. Los otros doce valores propuestos llevan exactamente `TODO: verify in Dataverse`. Se prefiere `.label` si pertenece al vocabulario público español permitido; una etiqueta técnica o inesperada no se muestra directamente.
4. **Paginación:** FetchXML simple con `count` y `page`, un segundo orden por ID para desempatar y `results.more_records`. Su límite documentado es de 50.000 registros; por ello se admiten páginas 1–5000. Las entradas inválidas vuelven a 1. No se aceptan cookies de paginación proporcionadas por el navegador.
5. **Errores:** el texto emitido dentro de la consulta se captura y nunca se publica. No se inventa un try/catch Liquid. Los errores que aborten el renderizado requieren los errores personalizados de plataforma habilitados; véase el traspaso de entorno.
6. **Pruebas reales:** autenticación, permisos efectivos, redirecciones, comportamiento de etiquetas/alias, caché entre contactos y fechas de negocio no pueden certificarse sin el entorno, que está fuera del alcance autorizado.

Los detalles y las fuentes están en [METADATA_EVIDENCE.md](METADATA_EVIDENCE.md). El resultado de CI y la matriz pendiente están en [VALIDATION.md](VALIDATION.md).
