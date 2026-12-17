# Seguridad de CaseFlow Classic

## Capas de protección

Las restricciones de lectura nativas protegen las rutas privadas. Los Table Permissions limitan los registros. Las consultas añaden el filtro `al_applicantcontactid = user.id` como defensa adicional. Una condición Liquid comprueba también la sesión y la pertenencia explícita al rol antes de ejecutar la consulta.

Estas capas no son intercambiables: ocultar un enlace o escribir un filtro FetchXML no configura los permisos de Power Pages.

| Recurso | Alcance | Lectura | Create / Write / Delete / Append / Append To | Rol |
| --- | --- | --- | --- | --- |
| al_request | Contact: al_contact_request_applicant | Sí | Todos deshabilitados | CF External Applicant |
| al_requesttype | Global | Sí | Todos deshabilitados | CF External Applicant |
| My Cases | Restrict Read, All content | Restringida | No se conceden permisos de edición de página | CF External Applicant |
| Case Details | Restrict Read, All content | Restringida | No se conceden permisos de edición de página | CF External Applicant |
| Home y caseflow.css | Público | Sí | Sin permisos adicionales de tablas | Ninguno |

## Asignación administrativa del rol

Procedimiento pendiente para una persona administradora del sitio, fuera de esta implementación de fuentes:

1. Abrir la aplicación de gestión del sitio clásico correcto y seleccionar Web Roles.
2. Verificar que CF External Applicant corresponde a ese sitio y tiene Anonymous Users Role = No y Authenticated Users Role = No.
3. Seleccionar el contacto autorizado para el acceso al portal y asociarlo explícitamente a CF External Applicant desde la relación Contacts/Web Roles.
4. Comprobar que la identidad autenticada del ciudadano corresponde a ese contacto.
5. Validar con una cuenta de prueba autorizada y otra sin el rol. Revocar la asociación cuando termine la autorización.

El flag Authenticated Users Role no indica que el rol solo pueda usarse tras iniciar sesión: lo convierte en el rol predeterminado de todas las personas autenticadas. Por eso se mantiene desactivado. No se exportan contactos ni asignaciones de personas a roles.

## Datos y salida

- Se seleccionan exclusivamente los campos autorizados de la solicitud.
- El lookup de solicitante se utiliza solo en condiciones. No se devuelve ni se muestra.
- El tipo se obtiene mediante un join exterior y únicamente su nombre.
- Los permisos de tabla no constituyen una restricción por columna: la minimización de columnas se implementa en las consultas y la salida. No hay Web API habilitada ni otros componentes de consulta en estas fuentes.
- La clave de solicitud solo aparece en el enlace de detalle, codificada como parámetro URL.
- No se usa un ID de contacto recibido desde URL, cookie, formulario o navegador.
- Todos los valores dinámicos se escapan, incluidas las descripciones. CSS conserva sus saltos de línea sin interpretar HTML.
- Un GUID válido de otro contacto no supera la combinación de Table Permissions y filtro por solicitante.
- La respuesta de detalle es la misma para ID ausente, malformado, inexistente o inaccesible.
- El resultado de diagnóstico de la consulta se captura y no se devuelve. No se escriben logs con datos de solicitantes.

## Autenticación y errores

Las reglas de página deben enviar a los visitantes anónimos al inicio de sesión nativo. Los enlaces utilizan las propiedades nativas de website, sin reconstruir rutas de autenticación. La configuración de un proveedor y el comportamiento HTTP de redirección se comprobarán en el sitio real.

Si la plataforma aborta por completo el renderizado, Liquid no aporta un try/catch documentado. Deben permanecer habilitados los errores personalizados de plataforma. No habilitar mensajes detallados ni errores personalizados de plugins para visitantes.

Los permisos son acumulativos. Antes de una integración futura, revisar los demás roles y permisos existentes en el sitio: otro permiso Global o un rol predeterminado con lectura de solicitudes puede ampliar el acceso. Una regla Grant Change heredada puede prevalecer sobre Restrict Read. No se ha inspeccionado ni modificado la seguridad de ningún entorno.

Véanse [ENVIRONMENT_HANDOFF.md](ENVIRONMENT_HANDOFF.md) y [VALIDATION.md](VALIDATION.md).
