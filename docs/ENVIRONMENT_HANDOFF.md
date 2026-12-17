# Traspaso de entorno — pendientes explícitos

**No se ha conectado a ningún entorno.** Este documento describe comprobaciones futuras para una persona autorizada. No constituye evidencia de ejecución ni autorización para publicar dentro de esta tarea.

## TODO 1 — Vincular la identidad del sitio clásico

El destino estaba vacío. Se han generado GUID estables para recursos nuevos; no proceden de una exportación real.

- Obtener por el proceso autorizado del equipo las fuentes de un sitio **clásico** con Enhanced Data Model.
- Reconciliar `.powerpages-site/website.yml` con ese sitio. No apuntarlo al ID del code-site de referencia.
- Mantener la infraestructura nativa de autenticación, las páginas/markers de sistema y las demás configuraciones legítimas de esa exportación.
- Si hay Home o recursos equivalentes existentes, actualizar sus identificadores y referencias de forma consistente. No duplicar páginas raíz ni roles con el mismo propósito.
- Conservar los tres Page Templates con Use Website Header and Footer desactivado: CF Layout produce el documento completo para estas páginas.
- Verificar cómo el proceso tradicional del equipo coloca la carpeta raíz del sitio. La carpeta `.powerpages-site/` aquí es una organización de fuentes, no una prueba de importación.

## TODO 2 — Completar el idioma español

La referencia solo proporciona el registro inglés. No se ha inventado el ID del registro Portal Language español.

- En `site-languages/Spanish.websitelanguage.yml`, completar `portallanguageid` con el ID verificado del registro español es-ES habilitado en el destino.
- Incorporar la copia `.portalconfig/Spanish.portallanguage.yml` de la exportación real si el formato de esa exportación la incluye. No crear un ID arbitrario para un registro de idioma existente.
- Reconciliar el ID de Website Language con `defaultlanguage` y los tres `webpagelanguageid`.
- Verificar español como idioma predeterminado, LCID 3082, etiquetas nativas en español y las rutas sin prefijo de idioma.
- Ejecutar la validación con `--require-bound-language` una vez completado ese dato. Actualmente debe fallar.

## TODO 3 — Verificar el contrato Dataverse existente

Sin crear ni cambiar ninguna tabla o columna:

- Confirmar que `al_requesttypeid` es la clave primaria de `al_requesttype` y el lookup del mismo nombre en `al_request`.
- Confirmar que `al_contact_request_applicant` relaciona contact con `al_request.al_applicantcontactid`.
- Confirmar los doce valores de estado no verificados en CF Status Label. Ajustar únicamente el mapa de fuente si la evidencia lo exige.
- Comprobar la representación de Choice `.label`/`.value` y del alias `cf_type_name` en Liquid.
- Confirmar el comportamiento de fecha de las dos columnas. Se usa `dd/MM/yyyy` sin conversión horaria inventada; una fecha User Local necesita aceptación cerca de medianoche.

## TODO 4 — Aplicar y verificar la seguridad nativa

Los YAML de permisos y reglas sí están implementados. Antes de utilizar el sitio:

- Verificar su asociación al sitio correcto y las asociaciones M:N al único rol previsto.
- Asignar el rol solo a contactos aprobados, siguiendo [SECURITY.md](SECURITY.md).
- Revisar permisos acumulativos de otros roles, reglas heredadas y recursos existentes. No eliminar recursos ajenos sin evaluar su función.
- Confirmar el inicio y cierre de sesión nativos. No hay proveedores de identidad, credenciales ni secretos en el repositorio.
- Comprobar la redirección anónima de ambas URLs al inicio de sesión. El proveedor activo, la configuración nativa y las rutas de sistema deben existir en el sitio base.
- Mantener habilitados los errores personalizados del host; no exponer excepciones a visitantes.

## TODO 5 — Aceptación de ejecución

Seguir la matriz de [VALIDATION.md](VALIDATION.md), incluyendo dos contactos, retirada de rol, paginación, errores, móvil y teclado.

En particular:

- Verificar `results.more_records` y que una consulta dentro de `capture` conserva la variable de resultados en el runtime destino.
- Comprobar que los errores recuperables dentro del tag no salen de la captura. Si la plataforma aborta el renderizado, debe actuar su página de error segura. No se garantiza el texto exacto del detalle para un fallo general del host.
- Comprobar aislamiento de caché entre sesiones: nunca debe aparecer un expediente de otro contacto.
- Comprobar el límite de paginación simple. Si un contacto pudiera tener más de 50.000 expedientes, revisar el diseño antes de producción.
- Confirmar que los activos y el comportamiento nativo de autenticación siguen funcionando con el layout propio.

## Límite de esta entrega

El único sistema remoto modificado es `jotakv/caseflow-portal-classic`. No se ejecutan comandos PAC, no se cambian datos o seguridad de entornos, no se activa un sitio y no se cambia su visibilidad.
