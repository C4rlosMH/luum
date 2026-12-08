# Bitácora técnica — Lúum

Registro paralelo conforme a PRISMA. Fechas locales del proyecto.

## M00.01 — Preparación del entorno

**Periodo:** 7–8 de diciembre de 2026. **Estado:** completado según evidencia comunicada por el propietario.

Objetivo: preparar Flutter, Android y herramientas de desarrollo, y validar ejecución en un dispositivo físico.

Incidencias: interrupción de descarga de Gradle; el reintento permitió verificar Gradle 9.5.0. Después se detectó la ausencia del NDK 28.2.13676358 y se indicó su instalación mediante SDK Manager. El propietario confirmó la ejecución exitosa de la aplicación temporal `C:\dev\luum_smoke_test`. No se dispone de la salida final completa de compilación ni de una prueba de hot reload con cambios visuales.

## M00.02 — Arquitectura y preparación del espacio

**Fecha:** 2026-12-08. **Estado:** completado.

El directorio `Q:\Aura Beh\luum` estaba vacío y no pertenecía a un repositorio Git. Se aprobaron DM-01 a DM-06 y el identificador DM-07. Véase decisiones.md. No se modificó el backend durante estos pasos.

## M01.01 — Inicialización del proyecto Flutter

**Fecha:** 2026-12-08. **Estado:** calidad validada; cierre documental y primer commit pendientes de confirmación.

**Objetivo:** generar una aplicación mínima propia, con Git, identificador técnico y prueba de arranque.

**Construcción:** `flutter create --empty --org mx.aurabeh --project-name luum --platforms=android .` generó 34 archivos y resolvió dependencias. `git init -b main` creó el repositorio. Se propusieron la personalización de `pubspec.yaml`, `lib/main.dart`, `android/app/src/main/AndroidManifest.xml` y la incorporación de `test/app_test.dart`. El propietario confirmó que observa la pantalla en su teléfono. Se conservó `material_ui` generado por Flutter.

**Calidad (resultados comunicados por el propietario):**

| Comprobación | Evidencia |
|---|---|
| Namespace y applicationId | Ambos `mx.aurabeh.luum` en build.gradle.kts |
| Análisis inicial | No issues found! (25.0s) |
| Análisis posterior | No issues found! (5.4s) |
| Prueba automatizada | `00:02 +1: All tests passed!` |
| Ejecución física | Confirmación visual del propietario; Android 17, API 37, ARM64 |
| Git | Rama main inicializada; identidad configurada; archivos todavía sin seguimiento en la última salida |

**Registro:** README.md, arquitectura.md, decisiones.md y esta bitácora preparados para incorporar al repositorio. La modificación exacta del nombre visible en el manifiesto, contenido final de archivos y listado de archivos a versionar se deben comprobar localmente antes del commit. No se ha verificado la publicación remota ni la disponibilidad del identificador en Google Play.

**Pendientes de cierre:** revisar cambios y exclusiones, verificar nombre de Android, incorporar documentación, crear primer commit y confirmar su hash y estado limpio. Registrar el resultado real al concluir.

**Siguiente entrega propuesta:** M01.02 — Fundación arquitectónica. Sin cambios al backend ni incorporación de nuevas dependencias en M01.01.
