# Solicitud de Servicio: Finalización de Build y Firma (Flutter/Android)

**Contexto del Proyecto**
"Gestor de Cheques" es una aplicación móvil desarrollada en Flutter (v3.x) que utiliza SQLite para persistencia local. El código fuente es funcional y estable en modo Debug.

**El Problema**
El entorno de desarrollo actual (Windows) presenta conflictos de permisos/rutas que impiden la correcta generación del archivo `upload-keystore.jks` y, consecuentemente, fallar el task `:app:validateSigningRelease` de Gradle.

**Objetivo**
Necesitamos un desarrollador con entorno Android configurado correctamente (Mac/Linux/Windows limpio) para generar los artefactos de producción.

**Entregables Requeridos**

1.  **Keystore Válido**:
    *   Generar un archivo `upload-keystore.jks` nuevo.
    *   **Importante:** Entregar las credenciales (storePassword, keyPassword, keyAlias) de forma segura.

2.  **Configuración de Firma**:
    *   Configurar el archivo `android/key.properties` con las credenciales generadas.
    *   Asegurar que `android/app/build.gradle` apunte correctamente a este archivo para el `buildType` release.

3.  **APK de Producción (Release)**:
    *   Ejecutar `flutter build apk --release --target-platform android-arm64`.
    *   El archivo resultante (`app-release.apk`) debe pesar entre 15-20MB (aprox) y estar firmado correctamente.

4.  **Repositorio**:
    *   Hacer Push de los cambios de configuración al repositorio (excluyendo el `.jks` y `.properties` si se desea seguridad, o incluyéndolos si es un repo privado de confianza).

**Repositorio Actual**
*   URL: https://github.com/gambaruCien/gestor-de-cheques
*   Rama: `main`

**Stack Técnico**
*   Flutter: 3.27.x (Stable)
*   Dart: 3.x
*   Android Compile SDK: 34
*   Gradle Plugin: Última versión compatible
