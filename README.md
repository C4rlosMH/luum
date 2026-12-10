# Lúum

Aplicación móvil de exploración turística, cultural y territorial vinculada a la red ferroviaria. El piloto se orienta al Tren Maya. Lúum es un cliente independiente de Aura beh, su backend de distribución y sincronización.

## Estado

Versión inicial: `0.1.0+1`. M00 y M01 concluidos el 8 de diciembre de 2026; registro de cierre de M01.02 en `4137826` y README de cierre en `5dc5c1a` (commits locales confirmados). Incremento actual: **M02 — Persistencia y distribución Offline First**. Auditoría M02.01 registrada en `d32ba45`; DM-10 aprobada (Drift sobre SQLite). M02.03: diseño de persistencia aprobado mediante DM-11 el 8 de diciembre de 2026. M02.04.01: Drift 2.35.4, drift_dev 2.35.3 y build_runner 2.17.1 instalados; dependencia transitiva sqlite3 3.9.3. Resolución, análisis, 87 pruebas y compilación APK debug validados el 8 de diciembre de 2026. M02.04.02: conexión SQLite validada en Windows (6 pruebas nuevas). M02.04.03: cuatro tablas de control del catálogo público validadas en Windows (18 pruebas nuevas). M02.04.04: dos tablas territoriales validadas (12 pruebas nuevas). M02.04.05: cuatro tablas ferroviarias validadas (16 pruebas nuevas; 10 tablas públicas). M02.04.06: seis tablas culturales y multimedia validadas (20 pruebas nuevas; 16 tablas ordinarias públicas). M02.04.07: nueve pruebas de calidad aprobadas en Windows, 11 índices explícitos, sondas R*Tree y FTS5 operativas y esquema v1 exportado. M02.04.08: validación integral completada en Windows y Android físico (SQLite nativo 3.54.1 en Android); esquema v1 registrado en `0fc18a9`. M02.04 cerrado en `e606a06`. **M02.05 — Servicio de descarga de paquetes offline** (validado localmente; cierre `d429036`), M02.05.01: modelo de metadatos v1 validado (18 pruebas nuevas), registrado en `66dfc22`. M02.05.02: consulta remota de paquetes publicados validada (14 pruebas nuevas), registrada en `16587be`. M02.05.03a: contrato binario offline validado (14 pruebas nuevas). M02.05.03b: streaming binario validado con adaptador Dio simulado (18 pruebas nuevas). M02.05.04: descarga temporal, progreso y cancelación validados con adaptador simulado y archivos reales (14 pruebas nuevas). M02.05.05: cuatro pruebas de integración HTTPS local aprobadas. M02.06 — Integridad y seguridad de paquetes: M02.06.01, verificación SHA-256 validada (9 pruebas nuevas). M02.06.01 registrado en `27347a6`. M02.06.02a: inspección estructural ZIP validada (18 pruebas nuevas), registrada en `2d1b295`. M02.06.02b, parte 1: auditoría acotada de contenido ZIP validada en Windows (9 pruebas nuevas); registro Git confirmado en `4a78c18`. Histórico: M02.06.02b, parte 2, evaluación de finalización estricta DEFLATE. Prototipo C/zlib 1.3.1 verificado en Linux; diagnóstico Windows del 9 de diciembre de 2026: 14 casos, 6 discrepancias (aceptaciones indebidas), 0 rechazos indebidos y 286/286 pruebas Flutter. DM-12 aprobada por el propietario el 9 de diciembre de 2026: zlib mediante Dart FFI. DM-12 registrada en `383b3be`. zlib 1.4 seleccionada; SHA-256 del ZIP oficial confirmado por el propietario. Importación de fuentes validada el 9 de diciembre de 2026: 18 archivos upstream verificados byte a byte, licencia conservada, inventario UPSTREAM.json, seis pruebas Python aprobadas. M02.06.02b.2.02 registrado en `5611c72`. M02.06.02b.2.03: ABI C v1 compilada con fuentes zlib 1.4 en Windows x64 y validada el 9 de diciembre de 2026 (14/14 casos del corpus, incluidas seis regresiones de finalización; CRC externo, límites y 100 ciclos de creación/destrucción). ABI registrada en `c735694`. M02.06.02b.2.04a: primer enlace Dart FFI mediante build hook en paquete aislado Windows x64 satisfactorio; ABI 1, zlib 1.4, 100 ciclos y argumento inválido rechazado. Registro 04a confirmado en `2506ac6`. M02.06.02b.2.04b: 23/23 pruebas Dart aisladas, análisis sin incidencias; cinco archivos con fecha futura corregidos, dos ejecuciones satisfactorias (segunda sin recompilación). 04c–07: paquete local luum_strict_deflate 0.1.0 integrado; Windows x64: 323/323 pruebas Flutter, diagnóstico 14/14 sin discrepancias, análisis sin incidencias; Android físico ARM64 API 37: 14/14 pruebas de regresión ZIP aprobadas. Sin cambios de versiones de otras dependencias. M02.06.02 validado funcionalmente en ambas plataformas; registro Git: cambios anteriores ya no aparecen en el estado corto; hash de cierre no informado. M02.06.03 validado: 22/22 pruebas nuevas, 345/345 acumuladas en Windows y análisis sin incidencias. M02.06.04–06: 38/38 pruebas de catálogo y correspondencia multimedia aprobadas en Windows; total 383/383. Corrección de estilo confirmada; análisis sin incidencias. Decodificación WebP acotada: 13/13 pruebas Windows, total 396/396. Suite Android multimedia sin resultado final aportado. No se autoriza instalación.

DM-08 prioriza servicios antes de presentación. La interfaz actual es una pantalla técnica de arranque, no el Inicio definitivo.

### Capacidades validadas

- Configuración centralizada de Aura beh (`AuraBehConfig`) y clasificación de errores (`ApiFailure`).
- Cliente HTTP encapsulado (`ApiClient`, `DioApiClient`) con Dio 5.11.1, conforme a DM-09.
- Servicio `BackendHealthService` y herramienta `tool/diagnose_backend.dart`.
- 414 pruebas automatizadas aprobadas en Windows (401 previas, 11 del instalador y 2 de esquema/migración); desglose previo (incluidas 3 de integración HTTP local, 6 de conexión SQLite, 18 de control del catálogo, 12 territoriales, 16 ferroviarias y 20 culturales/multimedia, 9 de calidad del esquema, 18 de metadatos offline y 14 de consulta remota, 14 del contrato binario, 18 de streaming y 14 de descarga temporal y 4 de integración HTTPS local y 9 de verificación SHA-256 y 18 de inspección estructural ZIP y 9 de auditoría acotada de contenido ZIP); análisis estático: cero incidencias en la última ejecución confirmada.
- Android físico (ARM64, Android 17/API 37): 3/3 pruebas de persistencia y 14/14 de seguridad ZIP aprobadas en ejecuciones separadas (17/17 en conjunto); SQLite 3.54.1, persistencia física, rollback, integridad, R*Tree y FTS5 verificados. `integration_test` pertenece al SDK Flutter y es una dependencia de desarrollo.
- SQLite nativo en Windows: apertura, FK, transacciones, rollback y persistencia física validados.
- Catálogo público v1: 16 tablas ordinarias, 11 índices explícitos, cinco planes de consulta comprobados y sondas temporales R*Tree/FTS5 satisfactorias. No son pruebas de rendimiento.
- Referencia de esquema exportada por Drift: `drift_schemas/catalog/drift_schema_v1.json` (90,260 bytes). Conservarla en Git como línea base de futuras migraciones.
- Modelo `OfflinePackageMetadata`: contrato v1 validado, versiones decimales comparadas con BigInt por alcance; no implica descarga ni instalación.
- Fuente `OfflinePackageRemoteDataSource`: inventario por sistema, lista vacía válida, rechazo de registros incompatibles y alcances duplicados; validación mediante ApiClient simulado y servidor HTTPS local de pruebas; sin consulta a Aura beh real.
- Contrato `OfflinePackageDownloadContract`: validación de cabeceras ZIP y longitud incremental; todavía no verifica el hash real ni instala contenido.
- `BinaryApiClient` y `OfflinePackageBinaryDataSource`: streaming HTTPS, validación de cabeceras y longitud, clasificación de errores y liberación de la petición, probados con adaptador simulado. También probado mediante HTTPS local con transporte nativo; sin descarga contra Aura beh real ni verificación criptográfica todavía.
- `OfflinePackageDownloadService`: escritura incremental a directorios temporales exclusivos, progreso, cancelación, control de concurrencia por instancia y limpieza de parciales, validados con adaptador simulado y archivos físicos. El ZIP sigue sin verificar criptográficamente; no se instala.
- Integración HTTPS local: inventario, streaming, escritura física y descarte de ZIP sintético, inventario vacío, retirada HTTP 404 y rechazo de certificado no confiable. 4/4 pruebas aprobadas. No equivale a una prueba contra Aura beh real.
- Diagnóstico real desde Windows: `/health` en 74 ms, `/ready` en 56 ms, código de salida 0. Mediciones de una ejecución, no indicadores de rendimiento general.

- `OfflinePackageHashVerifier`: tamaño y SHA-256 real por lectura incremental, 9 pruebas aprobadas; `crypto: 3.0.8` pasa a dependencia directa. No acredita autenticidad ni impide modificaciones posteriores.

- `OfflineZipInspector`: inspección estructural de ZIP clásico, 18 pruebas aprobadas. Verifica límites declarados, rutas, cabeceras y directorio central; no descomprime ni autoriza extracción.

- `OfflineZipPayloadAuditor`: lectura acotada de entradas STORED y DEFLATE, longitud real, CRC-32 y SHA-256 por entrada; 9/9 pruebas aprobadas en Windows. No extrae archivos. `RawZLibFilter` sustituido por zlib 1.4 mediante ABI C v1 y Dart FFI, sin fallback. Corpus ZIP 14/14 Windows y 14/14 Android; las seis discrepancias se eliminan. No autoriza instalación.

Pendientes: confirmación Android de decodificación WebP y presupuestos de producción (correspondencia de catálogo validada), integración del verificador completo, instalación atómica, recuperación de huérfanos, cuotas, coordinación global, migraciones futuras, servicios de negocio, autenticación, sincronización, cartografía y pantallas funcionales. Descarga desde Aura beh real y Android, cancelación sobre red real y memoria bajo carga máxima aún no validadas.

### Finalización DEFLATE (integrada y validada)

El prototipo aislado de `tool/prototypes/strict_deflate/` coincide con el oráculo Python/zlib en 14/14 casos sintéticos en Linux. No aumenta las 286 pruebas Flutter ni acredita Windows/Android. El diagnóstico `dart run tool/diagnose_deflate.dart` compara el auditor actual con el criterio estricto y no autoriza instalación. DM-12 aprobada. El diagnóstico Windows confirmó seis aceptaciones indebidas. El código fuente nativo se incorporó en `5611c72`; la ABI C v1 ya se compiló en Windows. El paquete local FFI 0.1.0 está incorporado a Lúum. El propietario confirmó el SHA-256 del ZIP oficial zlib 1.4. `tool/vendor_zlib.py` importó y verificó las fuentes oficiales en Windows; 6/6 pruebas Python, 286/286 Flutter y análisis sin incidencias. Véase `docs/M02.06.02b.2.02-fuentes-zlib.md`. La compilación aislada CMake Release x64 con `LUUM_SYSTEM_ZLIB_TEST_ONLY=OFF` y Python ctypes confirmó ABI 1 y zlib 1.4, 14/14 casos, comprobaciones adicionales y 100 ciclos de creación/destrucción. `flutter analyze` sin incidencias y 286/286 pruebas Flutter; las pruebas nativas no se suman a esa cifra. Enlace FFI y adaptador aislados satisfactorios (04a–b). Integración validada: 323/323 Flutter Windows, diagnóstico 0 diferencias y 14/14 Android. Se observaron avisos de formato del paquete interno y de archivos modificados durante build; no impidieron las pruebas. En el paquete aislado se corrigieron cinco fechas futuras; aún no se acredita la causa del aviso en Lúum ni la reproducibilidad binaria. Pendientes cancelación, memoria instrumentada, alineación Android 16 KiB y validaciones de paquete posteriores. Véase `docs/M02.06.02b.2.03-interfaz-nativa.md`.

## Entorno de referencia

- Flutter 3.50.2 stable; Dart 3.14.2.
- Android SDK 36 (build-tools 36.0.0), NDK 28.2.13676358, Gradle 9.5.0 (validados durante la preparación del entorno; la configuración generada del proyecto prevalece).
- JDK detectado por Flutter: 21.0.10. La ejecución directa de Gradle en el proyecto de prueba informó JDK 17.0.19.
- Windows, PowerShell, VS Code y Git. Visual Studio Build Tools 2022 17.14.46 (17.14.37930.15), MSVC 19.44.35230.0 (herramientas 14.44.35207), Windows SDK 10.0.26100.0, CMake 3.31.6-msvc6 y MSBuild 17.14.60, confirmados el 9 de diciembre de 2026. CMake 3.22.1 permanece en el SDK Android; Android sigue siendo la plataforma inicial.
- Plataforma inicial: Android. Identificador: `mx.aurabeh.luum`.

## Ejecución y calidad

Desde la raíz del repositorio, con el SDK instalado y un dispositivo Android autorizado:

```powershell
flutter pub get
flutter analyze
flutter test test
flutter devices
flutter run -d <ID_DEL_DISPOSITIVO>
```

Sustituir `<ID_DEL_DISPOSITIVO>` por el identificador real. Para terminar la sesión de depuración, pulsar `q`.

No se requiere conectar Aura beh para ejecutar la interfaz de arranque ni las pruebas automatizadas locales. No incluir credenciales, tokens, claves de firma ni datos privados en Git. Mantener `pubspec.lock` versionado. Para generar código de Drift, ejecutar `dart run build_runner build` desde la raíz antes de analizar y probar; versionar los archivos generados asociados al esquema y sus pruebas.

### Pruebas de persistencia en Android

Con el dispositivo conectado y autorizado, ejecutar:

```powershell
flutter test integration_test/catalog_android_test.dart -d <ID_DEL_DISPOSITIVO>
```

Las tres pruebas utilizan datos sintéticos y almacenamiento temporal. No requieren conexión a Aura beh. R*Tree y FTS5 son sondas de capacidad, no índices persistentes incorporados al catálogo v1.

### Diagnóstico contra Aura beh real (Windows)

Con Docker Desktop activo, PostgreSQL saludable y la tarea `AuraBeh-Luum` en ejecución, comprobar desde la raíz del repositorio:

```powershell
Invoke-RestMethod -Uri "http://127.0.0.1:4000/health"
Invoke-RestMethod -Uri "http://127.0.0.1:4000/ready"
dart run --define=AURA_BEH_BASE_URL=http://127.0.0.1:4000 tool/diagnose_backend.dart
$LASTEXITCODE
```

Se espera `status: ok`, `status: ready` y código de salida `0`. La URL local corresponde a Windows; no es la dirección del backend desde un teléfono. HTTP sin cifrado queda limitado al diagnóstico sin credenciales. No modificar Tailscale ni exponer PostgreSQL para estas pruebas.

## Documentación

- [Arquitectura](docs/arquitectura.md)
- [Decisiones](docs/decisiones.md)
- [Bitácora](docs/bitacora.md)
- [MCF-01: cobertura funcional y contratos](docs/MCF-01.md)
- [M02.01: auditoría del contrato offline](docs/M02.01-auditoria-offline.md)
- [M02.03: diseño relacional móvil (DM-11 aprobada)](docs/M02.03-diseno-persistencia.md)
- [M02.04.03: control local de paquetes](docs/M02.04.03-control-catalogo.md)
- [M02.04.04: persistencia territorial](docs/M02.04.04-territorio.md)
- [M02.04.05: persistencia ferroviaria](docs/M02.04.05-ferrocarril.md)
- [M02.04.06: persistencia cultural y multimedia](docs/M02.04.06-cultura-multimedia.md)
- [M02.04.07: índices y referencia del esquema v1](docs/M02.04.07-indices-migraciones.md)
- [M02.04.08: validación integral de persistencia](docs/M02.04.08-validacion-persistencia.md)
- [M02.05.01: metadatos de paquetes offline](docs/M02.05.01-metadatos-offline.md)
- [M02.05.02: consulta de paquetes publicados](docs/M02.05.02-consulta-offline.md)
- [M02.05.03a: contrato binario offline](docs/M02.05.03a-contrato-binario.md)
- [M02.05.03b: transporte binario](docs/M02.05.03b-streaming.md)
- [M02.05.04: descarga temporal](docs/M02.05.04-descarga-temporal.md)
- [M02.05.05: integración HTTPS local](docs/M02.05.05-integracion-descarga.md)
- [M02.06.01: verificación SHA-256](docs/M02.06.01-sha256.md)
- [M02.06.02a: inspección estructural ZIP](docs/M02.06.02a-inspeccion-zip.md)
- [M02.06.02b: auditoría acotada de contenido ZIP](docs/M02.06.02b-auditoria-contenido.md)
- [M02.06.02b, parte 2: evaluación de finalización DEFLATE](docs/M02.06.02b-finalizacion-deflate.md)
- [DM-12: decisión y selección inicial de zlib](docs/DM-12-zlib-ffi.md)
- [M02.06.02b.2.02: fuentes verificadas de zlib](docs/M02.06.02b.2.02-fuentes-zlib.md)
- [M02.06.02b.2.03: interfaz nativa C](docs/M02.06.02b.2.03-interfaz-nativa.md)
- [Esquema SQLite v1 exportado](drift_schemas/catalog/drift_schema_v1.json)

El desarrollo sigue PRISMA y las reglas técnicas del proyecto. Se trabaja por incrementos verificables, con registro paralelo de decisiones y resultados. Los cambios de arquitectura, stack, alcance y contratos públicos requieren aprobación del propietario.

## Mantenimiento del README

Actualizar este archivo cuando un incremento cambie el estado del proyecto, las capacidades validadas, las dependencias relevantes, las instrucciones de ejecución o los requisitos operativos. Incluir la actualización en el commit documental correspondiente y distinguir resultados comprobados de objetivos pendientes.

- [M02.06.02b.2.04a: sonda FFI aislada](docs/M02.06.02b.2.04a-sonda-ffi.md)

- [M02.06.02b.2.04–07: integración y regresión estricta](docs/M02.06.02b.2.04-07-integracion-estricta.md)

### Regresión ZIP en Android

`flutter test integration_test/strict_zip_android_test.dart -d <ID_DEL_DISPOSITIVO>`: 14/14 aprobadas en Android físico ARM64. Fixtures sintéticos; no instalación de paquetes ni red real.

### Manifiesto y avance visual

M02.06.03: `OfflinePackageManifestVerifier` validado con 22/22 pruebas nuevas; 345/345 Flutter Windows y cero incidencias. M02.06.04–06: validación de catálogo estructural, relacional y correspondencia multimedia 38/38; 383/383 en Windows. Corrección de estilo confirmada. Decodificación WebP: 13/13 Windows, total 396/396; cero incidencias. No implica instalación.

M07: maqueta independiente `flutter run -t tool/visual_preview.dart -d <ID_DEL_DISPOSITIVO>`; análisis aprobado, ejecución visual en teléfono confirmada por el propietario. No cambia `lib/main.dart`.

- [M02.06.03: manifiesto](docs/M02.06.03-manifiesto.md)
- [M02.06.04–06: catálogo y medios](docs/M02.06.04-06-catalogo.md)
- [M07: vista previa paralela](docs/M07-vista-previa-paralela.md)

- [M02.06.06: decodificación WebP acotada](docs/M02.06.06-decodificacion-webp.md)

Pruebas Android del nuevo bloque: `flutter test integration_test/offline_package_media_android_test.dart -d <ID_DEL_DISPOSITIVO>` (13 casos, sin salida final confirmada). El método `verifyWithMedia` exige presupuesto explícito, sin valores de producción fijados. No se autoriza instalación.

### M07 — Referencias visuales y desarrollo paralelo

Referencias recibidas: 5 HTML con tokens compartidos, 4 capturas con 8 vistas, WM-01 v1.0, Flow Refined v0.1 y launcher Android B-01 v1.0. M07.01 incorpora los 32 SVG originales y tokens comunes (sin registro de assets ni conexión al arranque productivo); cinco pruebas aprobadas (401/401 acumuladas en Windows; análisis sin incidencias). Se mantienen dos líneas de trabajo: instalación offline y servicios, junto con presentación desacoplada. No se amplía el alcance de beta.

- [M07.01: fundamentos visuales](docs/M07.01-fundamentos-visuales.md)

### M02.07 — Instalación de instantáneas y activación transaccional

`OfflineCatalogInstaller` entregado para validación: verifica ZIP y medios con presupuesto explícito, prepara objetos por SHA-256, proyecta las 12 tablas y cambia el head en una transacción. 11 pruebas nuevas propuestas (objetivo 412/412). No se conecta al arranque ni se habilita instalación productiva. Recuperación de huérfanos, rollback explícito, presupuestos operativos, Android multimedia y pruebas de carga pendientes.

- [M02.07: instalación y activación](docs/M02.07-instalacion-catalogo.md)

### M02.07 — Corrección de esquema local

Primera ejecución de instalación: 402 aprobadas, 10 fallidas, una incidencia `prefer_initializing_formals`. Las diez fallas provienen del CHECK generado `direct_meters <= 0.0`, en discrepancia con el límite finito previsto en `catalog_cultural.drift`. Última suite íntegramente aprobada: 401/401. Se entrega corrección mediante CAST de literal textual a REAL, migración local v1→v2 que conserva filas y restaura el índice, y dos pruebas adicionales (objetivo 414/414). No se cambia `schemaVersion: 1` del paquete de Aura beh ni se modifican fixtures para ocultar errores. No sobrescribir la referencia v1; generar y versionar la v2 tras aprobar pruebas. Validación independiente del SQL en SQLite Python, sin ejecución de Drift/Dart; regeneración, migración y pruebas Flutter pendientes. No instalar paquetes productivos.

- [M02.07: corrección de distancias y migración local](docs/M02.07-correccion-distancias.md)

### M02.07 — Evidencia de corrección y continuidad M02.08 / M03

El propietario confirmó build_runner (144 salidas), 414/414 Flutter Windows, cero incidencias de análisis y exportación de `drift_schemas/catalog/drift_schema_v2.json`. Se conservan v1 y v2. Instalación transaccional y migración sintética validadas en Windows; no se acreditó migración de una base productiva ni instalación real de Aura beh. No hay hash de commit para este bloque todavía.

M02.08: se entrega diagnóstico del snapshot activo y rollback local explícito al anterior, sin eliminar objetos ni disminuir el máximo histórico. M03: primera fuente de lectura de lugares publicados por alcance y snapshot activo, paginada. Objetivo 425/425 (11 nuevas), pendiente de ejecución. No es habilitación productiva: coordinación global, recuperación tras apagón, inventario/retirada, restauración de versión máxima tras rollback, cuotas y carga pendientes. Android multimedia y repetición de persistencia v2 pendientes de evidencia. `flutter_svg` pendiente de aprobación; M07.01 aprobado.

- [Esquema SQLite v2 exportado por el propietario](drift_schemas/catalog/drift_schema_v2.json)
- [M02.08 / M03: recuperación y lectura local](docs/M02.08-M03-recuperacion-lectura.md)
