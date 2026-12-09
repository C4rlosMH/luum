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

## Cierre confirmado M01.01 — 2026-12-08

El propietario informó `89d1643 (HEAD -> main) feat: inicializar proyecto móvil Lúum` y `nothing to commit, working tree clean`. Se confirma primer commit local y cierre del incremento; no se inspeccionó el árbol local completo ni se confirmó un remoto. Se propuso separar `main.dart` y `app/app.dart` en M01.02, pero aún no hay evidencia de ejecución de esa modificación.

## M01.02 — Revisión del orden y contratos — 2026-12-08

El propietario aprobó DM-08 y el plan M00–M07 revisado. Se revisó estáticamente `C4rlosMH/aura-beh` en `c95f0d58bc03a263757502eb4016cb5c2e48aa6d`, OpenAPI R03, contratos, rutas, generador del paquete offline y documentos R01/R04; se contrastó la exportación de código aportada y la continuidad de diseño. No se ejecutaron pruebas nuevas en Aura beh ni se consultó su base activa. La matriz MCF-01 registra cobertura y carencias; sus criterios son objetivos propuestos, no resultados de ejecución. Se conserva el contenido candidato protegido y no se han autorizado cambios de contrato. El siguiente paso es validar localmente el estado Git de Lúum y preparar infraestructura HTTP/configuración y sus pruebas sin pantalla funcional.

## M01.02 — Fundación arquitectónica e infraestructura

**Fecha:** 8 de diciembre de 2026.

**Estado:** Validación técnica satisfactoria.

### Componentes implementados

- Separación del punto de entrada y composición de la aplicación.
- Configuración centralizada mediante AuraBehConfig.
- Clasificación de errores mediante ApiFailure.
- Contrato de comunicación ApiClient.
- Implementación DioApiClient.
- Servicio BackendHealthService.
- Herramienta de diagnóstico ejecutable desde Dart.
- Pruebas unitarias y de integración HTTP.

### Evidencias de calidad

- Análisis estático: cero incidencias.
- Pruebas automatizadas: 87/87 aprobadas.
- Tiempo de análisis: 6.3 segundos.
- Tiempo de pruebas: 3 segundos.
- GET /health: status ok, 74 ms.
- GET /ready: status ready, 56 ms.
- Código de salida del diagnóstico: 0.

### Incidencias y resolución

1. Error de tipado en las pruebas del cliente HTTP, corregido mediante TypeMatcher.
2. Docker Desktop inicialmente detenido y tarea AuraBeh-Luum sin ejecución. Se restableció la operación iniciando Docker y la tarea programada.
3. No fue necesario modificar el código ni los contratos del backend.

### Pendientes y restricciones

- Validar comunicación desde Android mediante un canal HTTPS autorizado.
- Revisar posteriormente la recuperación automática de AuraBeh-Luum.
- Implementar persistencia SQLite y distribución offline.
- Incorporar autenticación y sincronización privada en sus incrementos correspondientes.
- Mantener diferida la construcción de pantallas funcionales conforme a DM-08.

**Resultado:** Infraestructura móvil de comunicación validada desde Windows contra Aura beh real.

## M02.04 — Implementación y validación de persistencia

**Fecha:** 8 de diciembre de 2026.

**Estado:** Validado técnicamente.

- DM-10 y DM-11 implementadas en el catálogo público.
- Drift 2.35.4 y SQLite nativo.
- 16 tablas ordinarias y 11 índices explícitos.
- Esquema v1 exportado: 90,260 bytes, registrado en el commit 0fc18a9.
- 168/168 pruebas aprobadas en Windows.
- 3/3 pruebas de integración aprobadas en Android físico, API 37.
- SQLite Android: 3.54.1.
- R*Tree y FTS5 verificados en ambas plataformas.
- Persistencia física, claves foráneas, transacciones, rollback e integridad verificados.
- Análisis estático: cero incidencias.

Pendientes: distribución e importación de paquetes, persistencia privada por cuenta, comunicación HTTPS desde Android y futuras migraciones.

Siguiente incremento: M02.05 — Servicio de descarga de paquetes offline.