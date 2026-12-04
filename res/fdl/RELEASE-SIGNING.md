# Firma pública de FDL QuickSupport

La rama de trabajo compila archivos de QA. La solicitud de firma se activa manualmente o con una etiqueta específica. Las tareas de firma requieren la aprobación del propietario en GitHub Actions. Los workflows generan artefactos para revisión. La publicación en la página de soporte es un paso posterior.

## Windows x64 y ARM64 con SignPath Foundation

1. Completa el build de QA de Windows x64 y ARM64. Verifica el hash, el nombre del producto, la arquitectura PE, el registro con el ID Server de FDL y la aprobación local de una sesión de prueba en ambos equipos.
2. Prepara una versión de QuickSupport en el fork público con su código correspondiente, la política de firma, la guía y la licencia AGPL-3.0. Usa el [formulario de SignPath](https://signpath.org/apply) cuando el proyecto cumpla las [condiciones de software libre](https://signpath.org/terms). Presenta las dos compilaciones Flutter de FDL.
3. Una vez aceptado, vincula la aplicación de GitHub de SignPath al fork. Registra [quicksupport-signpath.xml](quicksupport-signpath.xml) con el slug `fdl-quicksupport-windows-v1`. Define una política de firma con aprobación manual de cada solicitud.
4. Guarda `SIGNPATH_API_TOKEN` como secreto en el entorno GitHub `fdl-quicksupport-signing`. Configura allí las variables `SIGNPATH_ORGANIZATION_ID`, `SIGNPATH_PROJECT_SLUG` y `SIGNPATH_SIGNING_POLICY_SLUG`.
5. Lanza [el workflow de Windows](../../.github/workflows/fdl-quicksupport-windows.yml) con firma activada o con una etiqueta `fdl-quicksupport-windows-sign-v*` apuntando al commit revisado. Verifica ambos resultados, incluidos el editor `SignPath Foundation`, la arquitectura PE, el sello de tiempo y el SHA‑256.

## Windows x86 con la firma original

El job x86 obtiene el ejecutable oficial de [RustDesk 1.5.3](https://github.com/rustdesk/rustdesk/releases/tag/1.5.3), verifica que sea un PE de 32 bits y valida SHA-256, firma Authenticode, editor `PURSLANE` y sello de tiempo. La configuración de FDL se entrega en el nombre del archivo. Distribuye el nombre exacto que aparece en `SHA256SUMS.txt`. Conserva la atribución de RustDesk y la referencia a sus componentes de [Sciter](https://github.com/c-smile/sciter-sdk/blob/master/license.htm).

Mantén los archivos privados y credenciales en sus gestores. Conserva los SHA‑256 y los IDs de compilación, firma o notarización junto al commit de origen para verificar los binarios antes de publicarlos.
