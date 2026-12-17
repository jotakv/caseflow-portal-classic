# Validación de CaseFlow Classic

## Comprobaciones automáticas

`tests/validate.rb` comprueba:

1. Sintaxis YAML, campos evidenciados, IDs únicos y referencias entre recursos.
2. Un solo rol de asignación explícita, dos permisos de lectura y dos reglas Restrict Read.
3. Tres rutas nativas con contenido es-ES y una única hoja CSS.
4. Ausencia de frameworks, JavaScript, TypeScript, formularios, bundles, dependencias frontend y configuración Web API/code-site.
5. Escape de todas las expresiones de salida e identificadores solo en enlaces codificados.
6. Sintaxis portable Liquid, reconociendo sin ejecutar los tags nativos.
7. HTML semántico, herencia de layout y URLs nativas de autenticación.
8. Proyección FetchXML permitida, join de nombre, filtros por contacto y detalle, y orden estable.
9. Paginación de diez registros y uso de MoreRecords.
10. Fragmento real de validación GUID frente a entradas ausentes, inyección, Unicode, espacios, longitudes incorrectas y 200 variantes de GUID válidos.
11. Fragmento real de validación de página frente a enteros, límites y entradas malformadas.
12. Mapa de estados único, doce TODOs, fallback seguro y preferencia de etiqueta pública formateada.
13. Mensaje de detalle genérico único y vínculo de retorno.
14. Español explícito y aviso de vinculación de idioma pendiente.

El total de grupos de comprobación se imprime al ejecutar. El workflow solo usa permisos de lectura del repositorio y no recibe secretos.

## Alcance exacto

Shopify Liquid valida el subconjunto portable de la sintaxis y ejecuta directamente los fragmentos de parámetros y etiquetas. No es el motor de Power Pages. Los tags `fetchxml`, `extends` y `block` se registran en el validador para revisar su estructura sin consultas ni renderizado nativo. No hay un servicio de datos simulados en el sitio.

REXML analiza las consultas una vez sustituidas únicamente las tres interpolaciones controladas por valores sintéticos de prueba. Esto verifica su estructura, no la existencia real de columnas, relaciones o permisos en Dataverse.

La validación de idioma estricta debe fallar hasta completar el ID real de Portal Language. Los demás controles pueden pasar con esa dependencia explícitamente pendiente.

## Resultado de la ejecución

**17 grupos de comprobación superados** en GitHub Actions el 17 de diciembre de 2026.

- Commit de fuentes validado: `caa4767d72c58c8c158fd5e0b492431b409fcf34`.
- [Ejecución confirmada](https://github.com/jotakv/caseflow-portal-classic/actions/runs/50149891517), job `source-validation`: success.
- El resultado incluye el aviso explícito de Portal Language es-ES sin vincular; no equivale a una exportación importable.
- Los cambios posteriores que únicamente registren esta evidencia no alteran las fuentes validadas.

No se ha ejecutado Power Pages ni Dataverse.

## Matriz de aceptación de entorno — no ejecutada

| Escenario | Resultado esperado |
| --- | --- |
| Anónimo en Inicio | Página pública sin consulta ni datos privados |
| Anónimo en cualquiera de las páginas privadas | Redirección nativa al inicio de sesión |
| Autenticado sin CF External Applicant | Acceso privado denegado; ninguna consulta de negocio desde las plantillas |
| Contacto A con rol, expedientes A y B | Solo los de A |
| A abre un ID válido de B | Mismo mensaje genérico que un ID inexistente |
| ID ausente, malformado, con comillas o XML | Mensaje genérico; ninguna consulta de detalle |
| Expediente sin tipo | Se conserva el registro y aparece «Sin tipo» |
| 0, 1, 10, 11 y 21 expedientes | Filas y navegación correctas, máximo diez por página |
| Última página y página posterior | Sin siguiente falso; retorno disponible |
| Fechas iguales | Orden estable por ID como desempate |
| Descripción con HTML, comillas y saltos de línea | Texto escapado y legible, sin ejecución |
| Choice con etiqueta segura, sin etiqueta o desconocido | Etiqueta pública o fallback, nunca código |
| Permiso de tabla retirado | Sin registros ni detalles internos de error |
| Rol retirado tras cerrar y abrir sesión | Acceso denegado |
| Sesiones alternas A/B y navegación con historial | Sin filtración por caché |
| Fallo general de servidor | Error personalizado seguro, sin stack ni nombres internos |
| Teclado, lector de pantalla, zoom 200 %, móvil estrecho | Foco visible, landmarks, encabezados, tabla desplazable y detalle legible |
| Consulta cerca de medianoche | Fechas aceptadas según comportamiento de las columnas |
| Límite de 50.000 registros | Navegación acotada y aviso sin consulta fuera del límite |

Estas comprobaciones no deben marcarse como realizadas a partir del resultado de CI.
