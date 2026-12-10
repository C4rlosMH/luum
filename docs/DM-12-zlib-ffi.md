# DM-12 — Motor de descompresión estricta mediante zlib y Dart FFI

- Estado: aprobada por el propietario el 9 de diciembre de 2026; implementación pendiente.
- Alcance: M02.06.02b, parte 2; cliente Lúum, no Aura beh.
- Evidencia: [diagnóstico DEFLATE](M02.06.02b-finalizacion-deflate.md), 14 casos, seis aceptaciones indebidas del auditor actual, cinco válidos aceptados y tres inválidos rechazados. 286/286 pruebas Flutter Windows; cero incidencias. Las tres pruebas Android previas corresponden a persistencia, no a DEFLATE.

## Decisión y límites

Adoptar zlib upstream, con fuente fijada y verificada, mediante una interfaz C mínima y Dart FFI. Mantener una única descompresión por entrada en producción, sin fallback permisivo al motor anterior. Conservar el inspector ZIP, longitud, CRC-32, SHA-256 y límites existentes. No incorporar minizip, gzip, herramientas de contrib ni un analizador propio. No depender de DLL del PATH ni de símbolos internos del SDK. No se autoriza la instalación de paquetes hasta completar las validaciones pertinentes.

## Selección inicial de versión (M02.06.02b.2.02)

Seleccionada: zlib 1.4, publicada el 4 de noviembre de 2026 según su página oficial. El prototipo anterior utilizó 1.3.1 y no acredita la versión candidata. La publicación 1.4 incluye correcciones de seguridad (entre ellas CVE-2026-85091 y CVE-2026-4738) y corrige el estado final de raw DEFLATE cuando se agota exactamente el búfer de salida. No implica ausencia de vulnerabilidades.

- Fuente: https://www.zlib.net/zlib14.zip
- SHA-256 publicado por upstream: `38bc7ed1c8ac3c870a159623deacf74a46c393ae1ad23f1dca1ed8e272deb058`.
- Licencia esperada: zlib. Conservar texto y avisos originales, no atribuirse autoría upstream. Verificar licencia y versión en el archivo adquirido antes de incorporar fuentes.
- Estado de adquisición: el propietario descargó el ZIP oficial y confirmó mediante PowerShell que su SHA-256 coincide exactamente con el publicado. Importación y verificación por archivo pendientes. La firma GPG y la identidad de su firmante no se han verificado; el hash publicado no equivale a esa verificación.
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

En Windows: 6/6 pruebas Python (0.182 s), importación y verificación posterior del ZIP oficial exitosas, 18 archivos upstream byte a byte, licencia original e inventario inspeccionados; `flutter analyze` sin incidencias y 286/286 pruebas Flutter. Commit de fuentes pendiente de confirmación. GPG, enlace nativo, FFI y Android DEFLATE pendientes.
