# Evidencia de metadatos y API de plantillas

Fecha de inspección: 17 de diciembre de 2026. Toda evidencia de la referencia queda fijada al commit [ec7ac1b4180517e63f5742c1513442357ea33dbc](https://github.com/jotakv/caseflow-portal/tree/ec7ac1b4180517e63f5742c1513442357ea33dbc).

## Convenciones del repositorio

| Elemento | Evidencia verificable | Aplicación |
| --- | --- | --- |
| Web Template | [Default studio template YAML](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/.powerpages-site/web-templates/default-studio-template/Default-studio-template.webtemplate.yml) | `id`, `name`, archivo paralelo `.webtemplate.source.html` |
| Page Template | [Page Template YAML](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/.powerpages-site/page-templates/Default-studio-template.pagetemplate.yml) | `type: 756150001`, `webtemplateid`, `entityname: adx_webpage`, `usewebsiteheaderandfooter` |
| Páginas | [Home raíz](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/.powerpages-site/web-pages/home/Home.webpage.yml) y [contenido](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/.powerpages-site/web-pages/home/content-pages/en-US/Home.webpage.yml) | `isroot`, `rootwebpageid`, `parentpageid`, `webpagelanguageid`, `partialurl`, publicación y plantilla |
| Web Role | [Administrators YAML](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/.powerpages-site/web-roles/Administrators.webrole.yml) | Flags anónimo y predeterminado autenticado ambos false |
| Regla de página | [Grant Change YAML](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/.powerpages-site/webpage-rules/Grant-Change-to-Administrators.webpagerule.yml) | Directorio `webpage-rules`, sufijo `.webpagerule.yml`, `webpageid` y M:N `adx_webpageaccesscontrolrule_webrole` |
| Web File | [theme.css YAML](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/.powerpages-site/web-files/theme.css/theme.css.webfile.yml) | Directorio por archivo; contenido paralelo; annotationid/objectid/filename/mimetype |
| Website | [website.yml](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/.powerpages-site/website.yml) | `id`, `name`, `defaultlanguage`, `website_language` |
| Idioma | [English.websitelanguage.yml](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/.powerpages-site/site-languages/English.websitelanguage.yml) | `systemlanguage`, `publishingstate`, `portallanguageid`; el ID inglés no se reutiliza |
| Publicación | [Published YAML](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/.powerpages-site/publishing-states/Published.publishingstate.yml) | Estado de contenido; escribirlo en Git no publica un sitio |
| Home marker | [Home.sitemarker.yml](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/.powerpages-site/sitemarkers/Home.sitemarker.yml) | `name: Home`, `pageid` |
| URLs sin idioma | [MultiLanguage setting](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/.powerpages-site/site-settings/MultiLanguage-DisplayLanguageCodeInURL.sitesetting.yml) | Único site setting de la implementación |

## Fuentes oficiales complementarias

La referencia no incluye Table Permissions ni una regla Restrict Read. Estos recursos se respaldan con:

- [Microsoft: generador de Table Permissions](https://github.com/microsoft/power-platform-skills/blob/main/plugins/power-pages/scripts/create-table-permission.js), blob inspeccionado `d51cf40b02c936228b6395b18466d706b07da89a`: sufijo `.tablepermission.yml`, campos `entitylogicalname`/`entityname`, `contactrelationship`, seis flags de privilegio y asociación `adx_entitypermission_webrole`.
- [Referencia oficial Table Permission](https://learn.microsoft.com/en-us/power-apps/developer/data-platform/webapi/reference/mspp_entitypermission): Global = 756150000, Contact = 756150001. Se consulta como documentación, no como endpoint de un entorno.
- [Referencia oficial Web Page Access Control Rule](https://learn.microsoft.com/en-us/power-apps/developer/data-platform/webapi/reference/mspp_webpageaccesscontrolrule): Restrict Read = 2 y All content = 1.
- [Idiomas admitidos](https://learn.microsoft.com/en-us/power-pages/configure/enable-multiple-language-support): español de España, es-ES, LCID 3082; el lookup Portal Language requiere un registro real habilitado.
- [Fuente Git de Power Pages](https://learn.microsoft.com/en-us/power-platform/alm/power-pages/power-pages-source-control) y [modelo mejorado](https://learn.microsoft.com/en-us/power-pages/admin/enhanced-data-model): los recursos son metadatos nativos. Esta carpeta se entrega como fuentes para reconciliar con la exportación del sitio clásico, no como una migración automática desde un code-site.

## Liquid y FetchXML

| Contrato utilizado | Fuente oficial |
| --- | --- |
| `extends`, `block`, `include`, `fetchxml`, resultados y cierre explícito de tags XML | [Template tags](https://learn.microsoft.com/en-us/power-pages/configure/liquid/template-tags) |
| `capture` y `assign` | [Variable tags](https://learn.microsoft.com/en-us/power-pages/configure/liquid/variable-tags) |
| `user.id`, `user.roles`, `request.params`, Choice `.label`/`.value`, autenticación `website.sign_in_url_substitution`/`sign_out_url_substitution` | [Liquid objects](https://learn.microsoft.com/en-us/power-pages/configure/liquid/liquid-objects) |
| `split`, `remove`, `downcase`, `append`, `plus`, `minus`, `date`, `escape`, `url_encode` | [Liquid filters](https://learn.microsoft.com/en-us/power-pages/configure/liquid/liquid-filters) |
| Respuesta HTML completa con header/footer de plantilla desmarcados | [Web templates](https://learn.microsoft.com/en-us/power-pages/configure/web-templates) |
| Paginación simple `count`/`page`, desempate estable y límite 50.000 | [FetchXML paging](https://learn.microsoft.com/en-us/power-apps/developer/data-platform/fetchxml/page-results) |
| Restricciones de páginas y herencia | [Page security](https://learn.microsoft.com/en-us/power-pages/security/page-security) |
| Errores de plataforma y controles fuera de las fuentes | [View website error logs](https://learn.microsoft.com/en-us/power-pages/admin/view-portal-error-log) |

La documentación denomina **MoreRecords** al indicador de la colección; la plantilla lo consume como `results.more_records`, mediante la convención Liquid. No usa propiedades supuestas como has_next, total_pages o next_page. La comprobación de ese acceso en el runtime destino forma parte de la aceptación pendiente.

## Esquema CaseFlow

[dataverse.ts](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/src/types/dataverse.ts) identifica `AlRequestType.al_requesttypeid`, el lookup `_al_requesttypeid_value` de la forma OData y la relación `al_contact_request_applicant`. De ahí se deriva el join nativo `from="al_requesttypeid" to="al_requesttypeid"`; no se reutiliza la sintaxis OData en FetchXML. Esto es evidencia de código y del contrato aportado, no una inspección de la metadata real.

[requestStatus.ts](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/src/constants/requestStatus.ts) y [es-ES.json](https://github.com/jotakv/caseflow-portal/blob/ec7ac1b4180517e63f5742c1513442357ea33dbc/src/i18n/locales/es-ES.json) aportan los valores propuestos y el vocabulario público. Los textos técnicos del proceso se agrupan como «En tramitación».
