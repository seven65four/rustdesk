# Firma pública de FDL QuickSupport

La rama de trabajo compila archivos de QA. La solicitud de firma se activa manualmente o con una etiqueta específica. Las tareas de firma requieren la aprobación del propietario en GitHub Actions. Los workflows generan artefactos para revisión. La publicación en la página de soporte es un paso posterior.

## Windows con SignPath Foundation

1. Completa el build de QA de Windows x64. Verifica el hash, el nombre del producto, el registro con el ID Server de FDL y la aprobación local de una sesión de prueba.
2. Prepara una versión de QuickSupport en el fork público con su código correspondiente, la política de firma, la guía de instalación y la licencia AGPL-3.0. Usa el [formulario de SignPath](https://signpath.org/apply) cuando el proyecto cumpla las [condiciones de software libre](https://signpath.org/terms). El proveedor revisa el proyecto y autoriza el uso de su certificado.
3. Una vez aceptado, vincula la aplicación de GitHub de SignPath al fork. Registra [quicksupport-signpath.xml](quicksupport-signpath.xml) con el slug `fdl-quicksupport-windows-v1`. Define una política de firma con aprobación manual de cada solicitud.
4. Guarda `SIGNPATH_API_TOKEN` como secreto en el entorno GitHub `fdl-quicksupport-signing`. Configura allí las variables `SIGNPATH_ORGANIZATION_ID`, `SIGNPATH_PROJECT_SLUG` y `SIGNPATH_SIGNING_POLICY_SLUG`.
5. Lanza [el workflow de Windows](../../.github/workflows/fdl-quicksupport-windows.yml) con firma activada o con una etiqueta `fdl-quicksupport-windows-sign-v*` apuntando al commit revisado. Verifica la aprobación de SignPath, el editor `SignPath Foundation`, el sello de tiempo y el SHA‑256 del ejecutable firmado.

## macOS con Apple Developer ID

1. Busca el D‑U‑N‑S de FDL Solutions SRL y completa la [inscripción como organización](https://developer.apple.com/programs/enroll/). El titular autorizado debe verificar los datos de FDL, aceptar los acuerdos y activar la membresía.
2. El titular emite un [Developer ID Application](https://developer.apple.com/help/account/certificates/create-developer-id-certificates) para el equipo de FDL y exporta el certificado y su clave privada como un `.p12` con contraseña. Crea una [clave de equipo de App Store Connect](https://developer.apple.com/documentation/appstoreconnectapi/creating-api-keys-for-app-store-connect-api) para el servicio de notarización.
3. En `fdl-quicksupport-apple`, carga los secretos `APPLE_CERT_P12_B64`, `APPLE_CERT_PASSWORD` y `APPLE_NOTARY_KEY_P8_B64`. Configura las variables `APPLE_SIGN_IDENTITY`, `APPLE_TEAM_ID`, `APPLE_NOTARY_KEY_ID` y `APPLE_NOTARY_ISSUER_ID`. La identidad debe ser `Developer ID Application: <razón social aprobada por Apple> (<TEAM_ID>)`. El identificador de la app es `do.com.fdlsolutions.quicksupport`.
4. Lanza [el workflow de macOS](../../.github/workflows/fdl-quicksupport-macos.yml) con firma activada o con una etiqueta `fdl-quicksupport-macos-sign-v*` sobre el commit aprobado. Los paquetes Apple Silicon e Intel salen de la misma revisión. El workflow firma la aplicación y el DMG, exige estado `Accepted`, adjunta y valida el ticket de notarización, verifica Gatekeeper y calcula el SHA‑256 final.
5. Prueba los DMG en máquinas limpias de cada arquitectura. Verifica que el cliente obtenga ID, pida los permisos de macOS y permita aceptar y terminar una sesión real. [Distribución fuera de la Mac App Store](https://developer.apple.com/documentation/xcode/packaging-mac-software-for-distribution)

Mantén los archivos privados y credenciales en sus gestores. Conserva los SHA‑256 y los IDs de compilación, firma o notarización junto al commit de origen para verificar los binarios antes de publicarlos.
