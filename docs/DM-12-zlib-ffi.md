# DM-12 — Motor de descompresión estricta mediante zlib y Dart FFI

- Estado: aprobada por el propietario el 9 de diciembre de 2026; implementación integrada y regresión validada en Windows y Android.
- Alcance: M02.06.02b, parte 2; cliente Lúum, no Aura beh.
- Evidencia: [diagnóstico DEFLATE](M02.06.02b-finalizacion-deflate.md), 14 casos, seis aceptaciones indebidas del auditor actual, cinco válidos aceptados y tres inválidos rechazados. 286/286 pruebas Flutter Windows; cero incidencias. Las tres pruebas Android previas corresponden a persistencia, no a DEFLATE.

## Decisión y límites

Adoptar zlib upstream, con fuente fijada y verificada, mediante una interfaz C mínima y Dart FFI. Mantener una única descompresión por entrada en producción, sin fallback permisivo al motor anterior. Conservar el inspector ZIP, longitud, CRC-32, SHA-256 y límites existentes. No incorporar minizip, gzip, herramientas de contrib ni un analizador propio. No depender de DLL del PATH ni de símbolos internos del SDK. No se autoriza la instalación de paquetes hasta completar las validaciones pertinentes.

## Selección inicial de versión (M02.06.02b.2.02)

Seleccionada: zlib 1.4, publicada el 4 de noviembre de 2026 según su página oficial. El prototipo anterior utilizó 1.3.1 y no acredita la versión candidata. La publicación 1.4 incluye correcciones de seguridad (entre ellas CVE-2026-85091 y CVE-2026-4738) y corrige el estado final de raw DEFLATE cuando se agota exactamente el búfer de salida. No implica ausencia de vulnerabilidades.

- Fuente: https://www.zlib.net/zlib14.zip
- SHA-256 publicado por upstream: `38bc7ed1c8ac3c870a159623deacf74a46c393ae1ad23f1dca1ed8e272deb058`.
- Licencia esperada: zlib. Conservar texto y avisos originales, no atribuirse autoría upstream. Verificar licencia y versión en el archivo adquirido antes de incorporar fuentes.
- Estado de adquisición: el propietario descargó el ZIP oficial y confirmó mediante PowerShell que su SHA-256 coincide exactamente con el publicado. Importación y verificación de 18 archivos originales confirmadas; registro Git `5611c72`. La firma GPG y la identidad de su firmante no se han verificado; el hash publicado no equivale a esa verificación.
- No utilizar la rama develop ni resolver dinámicamente la última versión durante la compilación. Registrar el conjunto de archivos fuente, sus hashes, avisos y configuración de compilación cuando se incorporen; revisar avisos de seguridad antes de cada actualización y distribución.

Referencias consultadas el 9 de diciembre de 2026:
- https://www.zlib.net/ (versión, cambios, archivos y hashes)
- https://www.zlib.net/manual.html (contrato inflate)
- https://zlib.net/zlib_license.html (licencia)
- https://www.openwall.com/lists/oss-security/2026/11/05/10 (anuncio de correcciones)
- https://docs.flutter.dev/interop/bind-native-code (package_ffi y build hooks)

## Diseño de integración por validar

Usar un paquete interno de FFI con build hooks de Flutter, fuentes fijadas, compilación local, sin descargas automáticas durante build. Encapsular z_stream en C para evitar diferencias ABI entre Windows x64 y Android ARM64. Exportar únicamente la interfaz necesaria; no exponer punteros de zlib a consumidores del dominio. Se propone reservar `packages/luum_strict_deflate/src/third_party/zlib` para las fuentes; la plantilla y herramientas de compilación se validarán antes de integrar el paquete. No se modifica pubspec en esta entrega.

Criterios: Z_STREAM_END obligatorio, consumo exacto de entrada, sin concatenación ni bytes sobrantes, longitud exacta, presupuesto de salida comprobado antes de entregar bloques, cierre determinista, errores y cancelación, sin resultados parciales autorizados. Incorporar pruebas del corpus, límites de búfer, memoria, recursos y fallos del motor. Compilación y pruebas reales Windows x64 y Android ARM64, incluyendo 286 pruebas previas y nuevas regresiones. Revisar requisitos de empaquetado Android para las ABI soportadas y páginas de 16 KiB antes de distribuir.

## Continuidad

1. Registrar diagnóstico y decisión (este documento y README, índice de decisiones).
2. Adquirir y verificar archivo fuente; comprobar versión, licencia y procedencia. SHA-256 del ZIP confirmado; inventario local confirmado, 18 archivos verificados byte a byte.
3. Implementar ABI C y probar con fuente fijada.
4. Integrar FFI y compilación; después sustituir el motor DEFLATE en el auditor.
5. Ejecutar pruebas adversas, Windows, Android y cerrar documentalmente.

El auditor anterior sigue sin acreditar finalización estricta; no usarlo para autorizar instalaciones. No se ha modificado Aura beh, Tailscale, SQLite ni las dependencias existentes.

## Evidencia de cierre — 9 de diciembre de 2026

En Windows: 6/6 pruebas Python (0.182 s), importación y verificación posterior del ZIP oficial exitosas, 18 archivos upstream byte a byte, licencia original e inventario inspeccionados; `flutter analyze` sin incidencias y 286/286 pruebas Flutter. Commit de fuentes confirmado: `5611c72`. GPG, enlace nativo, FFI y Android DEFLATE pendientes.

## Evidencia ABI C — 9 de diciembre de 2026

Windows x64: CMake 3.31.6-msvc6, MSVC 19.44.35230.0, SDK 10.0.26100.0 y Build Tools 2022 17.14.46. Compilación Release con fuentes zlib 1.4 y `LUUM_SYSTEM_ZLIB_TEST_ONLY=OFF` satisfactoria. Python confirmó ABI 1, zlib 1.4, 14/14 casos (5 válidos aceptados, 9 inválidos rechazados incluyendo CRC externo), límites y 100 ciclos de creación/destrucción. Flutter 286/286 y análisis limpio. Las advertencias MSB8029 por directorio temporal y reconfiguración CMake no impidieron la compilación. No se ha acreditado ausencia de fugas, reproducibilidad binaria, exportaciones en Windows, FFI ni Android. La ABI aún no se incorpora al auditor; sigue bloqueada la instalación. Siguiente: prueba de build hook y resolución de dependencias aislada, antes de editar pubspec raíz.

## Evidencia inicial FFI (04a)

ABI registrada en `c735694`. Paquete externo generado con Flutter 3.50.2 / Dart 3.14.2. Resolución: code_assets 2.2.0, hooks 2.2.0, native_toolchain_c 0.19.6, ffi 2.2.0 (versiones ya presentes en Lúum), logging 1.3.0 en la sonda. `dart run bin/probe.dart` confirmó ABI 1, zlib 1.4, 100 ciclos create/destroy y rechazo de argumento inválido. El aviso `File modified during build. Build must be rerun.` apareció dos veces; causa y repetición en caché pendientes. El repositorio principal quedó limpio. Sin autorización de instalación ni sustitución del auditor; 286 pruebas Flutter siguen siendo la última línea base, no se volvieron a ejecutar en este paso.

## Evidencia 04b y entrega integrada 04c–07

Commit 04a `2506ac6` confirmado. El propietario confirmó 23/23 pruebas del adaptador aislado, ffi 2.2.0 promovida a dependencia normal, análisis de adaptador y pruebas sin incidencias. Cinco archivos tenían fecha futura; tras corregir únicamente LastWriteTimeUtc, dos sondas completaron ABI 1 y zlib 1.4; la segunda no mostró recompilación ni aviso. No acredita reproducibilidad binaria.

Se entrega paquete local no publicable, dependencias fijadas ya resueltas en la sonda (sin ffigen, example ni dependencias dev de plantilla), hook y adaptador basados en los ya probados; auditor con hash incremental y CRC síncronos, sin fallback; 23 pruebas portadas y 14 de regresión ZIP en Windows, mismo corpus en Android. Validación confirmada por el propietario: dependencia path 0.1.0 sin actualización de versiones preexistentes; análisis limpio; 323/323 Flutter Windows; diagnóstico 14 casos, 0 diferencias, 0 rechazos indebidos; 14/14 Android ARM64 API 37. Avisos de formato y build no bloquearon ejecución; reproducibilidad binaria, memoria, cancelación y alineación 16 KiB pendientes. Registro Git de integración pendiente. No se autoriza instalación.
