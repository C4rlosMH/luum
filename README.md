# Lúum

Aplicación móvil de exploración turística, cultural y territorial vinculada a la red ferroviaria. El piloto se orienta al Tren Maya. Lúum es un cliente independiente de Aura beh, su backend de distribución y sincronización.

## Estado

### Línea base vigente — 10 de diciembre de 2026

- **602/602 pruebas Windows y análisis sin incidencias**, confirmados por el propietario después de M02.11/M07.12. Android: 30/30 de suites históricas, no de los módulos privados. Último commit confirmado `6deb6cb`; cambios posteriores aún sin commit. Esquemas privados v1–v4 exportados. Catálogo público v2.
- Inicio: componentes independientes, encabezado flotante, búsqueda explícita, tarjetas con medios del catálogo, favoritos y consulta SQLite. Fuentes Bricolage Grotesque e Instrument Sans instaladas por el propietario y vistas en Android con `LUUM_LOCAL_FONTS=true`. Se conserva la bandera y la configuración local de pubspec.
- M07.11 / M03: isotipo original WM-01 (sin wordmark visible en el encabezado), selección de municipio desde el encabezado de Inicio mediante el servicio existente y eliminación del filtro municipal redundante en esa composición. Tres pruebas adicionales aprobadas (594/594 acumuladas). [Registro](docs/M07.11-M03-selector-territorial.md).
- Autenticación opcional; sesión volátil, favoritos locales y sincronización manual, itinerarios de lectura y borradores locales v4. No confundir demo sintética con producción. Pendientes: cierre operativo offline, integración real con Aura beh, motor cartográfico, selección de sistema/tramo, paradas y sincronización de itinerarios, seguridad persistente de sesión y conflictos.

### Punto de continuidad — 10 de diciembre de 2026 (Ciudad de México)

- Cierre del 9 de diciembre: commit local `0c8f2af` (main), **480/480 Windows**, análisis sin incidencias, `git status --short` vacío. Git señaló una línea final sobrante en pubspec.yaml, sin efecto funcional. Android 30/30 acumuladas de suites anteriores (3 persistencia v2, 14 ZIP, 13 multimedia), no de esta entrega.
- M02.10 / M04.03: restauración local explícita al máximo histórico tras rollback y filtros interactivos del panel del mapa mediante repositorio y controlador. Nueve pruebas aprobadas; 489/489 Windows y análisis sin incidencias (10 de diciembre de 2026). [Registro](docs/M02.10-M04.03-restauracion-filtros.md).
- M00/M01 concluidos. M02 validación operativa pendiente; M03 lectura interactiva local validada; M04 consultas y geometría, motor cartográfico pendiente; M07 pantallas compositivas y navegación compartida, vista previa aislada. M05.01 autenticación/sesión en memoria entregada para validación; favoritos, almacenamiento seguro, M06 itinerarios/sync pendientes.
- Navegación aprobada intacta: sigma 5, superficie 68% claro / 60% oscuro, selector 26% / 40%; variante de contraste 78%. `flutter_svg: 2.5.1` aprobado y resuelto; conservar lockfile y recursos SVG.
- No habilitar producción hasta validar recuperación ante interrupciones, cuotas, reparación, exclusión global, inventario real y carga. Continuar sesión, favoritos y evaluación cartográfica en paralelo con pantallas. No versionar ZIP de entrega.

Los registros históricos inferiores conservan el contexto de cada incremento; la línea base vigente al inicio de Estado prevalece.

Versión inicial: `0.1.0+1`. M00 y M01 concluidos el 8 de diciembre de 2026; registro de cierre de M01.02 en `4137826` y README de cierre en `5dc5c1a` (commits locales confirmados). Histórico de incrementos (M02, M03, M04 y M07 avanzan en paralelo): Auditoría M02.01 registrada en `d32ba45`; DM-10 aprobada (Drift sobre SQLite). M02.03: diseño de persistencia aprobado mediante DM-11 el 8 de diciembre de 2026. M02.04.01: Drift 2.35.4, drift_dev 2.35.3 y build_runner 2.17.1 instalados; dependencia transitiva sqlite3 3.9.3. Resolución, análisis, 87 pruebas y compilación APK debug validados el 8 de diciembre de 2026. M02.04.02: conexión SQLite validada en Windows (6 pruebas nuevas). M02.04.03: cuatro tablas de control del catálogo público validadas en Windows (18 pruebas nuevas). M02.04.04: dos tablas territoriales validadas (12 pruebas nuevas). M02.04.05: cuatro tablas ferroviarias validadas (16 pruebas nuevas; 10 tablas públicas). M02.04.06: seis tablas culturales y multimedia validadas (20 pruebas nuevas; 16 tablas ordinarias públicas). M02.04.07: nueve pruebas de calidad aprobadas en Windows, 11 índices explícitos, sondas R*Tree y FTS5 operativas y esquema v1 exportado. M02.04.08: validación integral completada en Windows y Android físico (SQLite nativo 3.54.1 en Android); esquema v1 registrado en `0fc18a9`. M02.04 cerrado en `e606a06`. **M02.05 — Servicio de descarga de paquetes offline** (validado localmente; cierre `d429036`), M02.05.01: modelo de metadatos v1 validado (18 pruebas nuevas), registrado en `66dfc22`. M02.05.02: consulta remota de paquetes publicados validada (14 pruebas nuevas), registrada en `16587be`. M02.05.03a: contrato binario offline validado (14 pruebas nuevas). M02.05.03b: streaming binario validado con adaptador Dio simulado (18 pruebas nuevas). M02.05.04: descarga temporal, progreso y cancelación validados con adaptador simulado y archivos reales (14 pruebas nuevas). M02.05.05: cuatro pruebas de integración HTTPS local aprobadas. M02.06 — Integridad y seguridad de paquetes: M02.06.01, verificación SHA-256 validada (9 pruebas nuevas). M02.06.01 registrado en `27347a6`. M02.06.02a: inspección estructural ZIP validada (18 pruebas nuevas), registrada en `2d1b295`. M02.06.02b, parte 1: auditoría acotada de contenido ZIP validada en Windows (9 pruebas nuevas); registro Git confirmado en `4a78c18`. Histórico: M02.06.02b, parte 2, evaluación de finalización estricta DEFLATE. Prototipo C/zlib 1.3.1 verificado en Linux; diagnóstico Windows del 9 de diciembre de 2026: 14 casos, 6 discrepancias (aceptaciones indebidas), 0 rechazos indebidos y 286/286 pruebas Flutter. DM-12 aprobada por el propietario el 9 de diciembre de 2026: zlib mediante Dart FFI. DM-12 registrada en `383b3be`. zlib 1.4 seleccionada; SHA-256 del ZIP oficial confirmado por el propietario. Importación de fuentes validada el 9 de diciembre de 2026: 18 archivos upstream verificados byte a byte, licencia conservada, inventario UPSTREAM.json, seis pruebas Python aprobadas. M02.06.02b.2.02 registrado en `5611c72`. M02.06.02b.2.03: ABI C v1 compilada con fuentes zlib 1.4 en Windows x64 y validada el 9 de diciembre de 2026 (14/14 casos del corpus, incluidas seis regresiones de finalización; CRC externo, límites y 100 ciclos de creación/destrucción). ABI registrada en `c735694`. M02.06.02b.2.04a: primer enlace Dart FFI mediante build hook en paquete aislado Windows x64 satisfactorio; ABI 1, zlib 1.4, 100 ciclos y argumento inválido rechazado. Registro 04a confirmado en `2506ac6`. M02.06.02b.2.04b: 23/23 pruebas Dart aisladas, análisis sin incidencias; cinco archivos con fecha futura corregidos, dos ejecuciones satisfactorias (segunda sin recompilación). 04c–07: paquete local luum_strict_deflate 0.1.0 integrado; Windows x64: 323/323 pruebas Flutter, diagnóstico 14/14 sin discrepancias, análisis sin incidencias; Android físico ARM64 API 37: 14/14 pruebas de regresión ZIP aprobadas. Sin cambios de versiones de otras dependencias. M02.06.02 validado funcionalmente en ambas plataformas; registro Git: cambios anteriores ya no aparecen en el estado corto; hash de cierre no informado. M02.06.03 validado: 22/22 pruebas nuevas, 345/345 acumuladas en Windows y análisis sin incidencias. M02.06.04–06: 38/38 pruebas de catálogo y correspondencia multimedia aprobadas en Windows; total 383/383. Corrección de estilo confirmada; análisis sin incidencias. Decodificación WebP acotada: 13/13 pruebas Windows, total 396/396. Suite Android multimedia 13/13 confirmada el 9 de diciembre de 2026. No se autoriza instalación productiva.

DM-08 prioriza servicios antes de presentación. La interfaz actual es una pantalla técnica de arranque, no el Inicio definitivo.

### Capacidades validadas

- Configuración centralizada de Aura beh (`AuraBehConfig`) y clasificación de errores (`ApiFailure`).
- Cliente HTTP encapsulado (`ApiClient`, `DioApiClient`) con Dio 5.11.1, conforme a DM-09.
- Servicio `BackendHealthService` y herramienta `tool/diagnose_backend.dart`.
- 602 pruebas automatizadas aprobadas en Windows (10 de diciembre de 2026), análisis sin incidencias.
- Android físico (ARM64, Android 17/API 37): 3/3 pruebas de persistencia v2, 14/14 de seguridad ZIP y 13/13 multimedia aprobadas en ejecuciones separadas (30/30 en conjunto); SQLite 3.54.1, persistencia física, rollback, integridad, R*Tree y FTS5 verificados. `integration_test` pertenece al SDK Flutter y es una dependencia de desarrollo.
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

Pendientes: presupuestos de producción, coordinación global, recuperación tras interrupciones, reparación de versión máxima, limpieza segura de huérfanos, cuotas, servicios de negocio, autenticación, sincronización, cartografía y pantallas funcionales. Instalación y rollback local explícito validados en Windows con fixtures, no habilitados en producción. Descarga desde Aura beh real y Android, cancelación sobre red real y memoria bajo carga máxima aún no validadas.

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

Pruebas Android del nuevo bloque: `flutter test integration_test/offline_package_media_android_test.dart -d <ID_DEL_DISPOSITIVO>` (13/13 casos aprobados en Android físico el 9 de diciembre de 2026). El método `verifyWithMedia` exige presupuesto explícito, sin valores de producción fijados. No se autoriza instalación.

### M07 — Referencias visuales y desarrollo paralelo

Referencias recibidas: 5 HTML con tokens compartidos, 4 capturas con 8 vistas, WM-01 v1.0, Flow Refined v0.1 y launcher Android B-01 v1.0. M07.01 incorpora los 32 SVG originales y tokens comunes (sin registro de assets ni conexión al arranque productivo); cinco pruebas aprobadas (401/401 acumuladas en Windows; análisis sin incidencias). Se mantienen dos líneas de trabajo: instalación offline y servicios, junto con presentación desacoplada. No se amplía el alcance de beta.

- [M07.01: fundamentos visuales](docs/M07.01-fundamentos-visuales.md)

### M02.07 — Instalación de instantáneas y activación transaccional

`OfflineCatalogInstaller` entregado para validación: verifica ZIP y medios con presupuesto explícito, prepara objetos por SHA-256, proyecta las 12 tablas y cambia el head en una transacción. 11 pruebas del instalador aprobadas tras la corrección del esquema v2. No se conecta al arranque ni se habilita instalación productiva. Recuperación de huérfanos, rollback explícito, presupuestos operativos, Android multimedia y pruebas de carga pendientes.

- [M02.07: instalación y activación](docs/M02.07-instalacion-catalogo.md)

### M02.07 — Corrección de esquema local

Primera ejecución de instalación: 402 aprobadas, 10 fallidas, una incidencia `prefer_initializing_formals`. Las diez fallas provienen del CHECK generado `direct_meters <= 0.0`, en discrepancia con el límite finito previsto en `catalog_cultural.drift`. Última suite íntegramente aprobada: 401/401. Corrección mediante CAST de literal textual a REAL, migración local v1→v2 que conserva filas y restaura el índice, y dos pruebas adicionales: 414/414 confirmadas. No se cambia `schemaVersion: 1` del paquete de Aura beh ni se modifican fixtures para ocultar errores. No sobrescribir la referencia v1; generar y versionar la v2 tras aprobar pruebas. Validación independiente del SQL en SQLite Python, sin ejecución de Drift/Dart; regeneración, migración sintética y pruebas Flutter posteriormente aprobadas. No instalar paquetes productivos.

- [M02.07: corrección de distancias y migración local](docs/M02.07-correccion-distancias.md)

### M02.07 — Evidencia de corrección y continuidad M02.08 / M03

El propietario confirmó build_runner (144 salidas), 414/414 Flutter Windows, cero incidencias de análisis y exportación de `drift_schemas/catalog/drift_schema_v2.json`. Se conservan v1 y v2. Instalación transaccional y migración sintética validadas en Windows; no se acreditó migración de una base productiva ni instalación real de Aura beh. No hay hash de commit para este bloque todavía.

M02.08: se entrega diagnóstico del snapshot activo y rollback local explícito al anterior, sin eliminar objetos ni disminuir el máximo histórico. M03: primera fuente de lectura de lugares publicados por alcance y snapshot activo, paginada. 425/425 aprobadas (11 nuevas) el 9 de diciembre de 2026; análisis sin incidencias. No es habilitación productiva: coordinación global, recuperación tras apagón, inventario/retirada, restauración de versión máxima tras rollback, cuotas y carga pendientes. Android físico: persistencia v2 3/3 (SQLite 3.54.1) y multimedia 13/13 confirmadas el 9 de diciembre de 2026. `flutter_svg` aprobado por el propietario; M07.01 aprobado.

- [Esquema SQLite v2 exportado por el propietario](drift_schemas/catalog/drift_schema_v2.json)
- [M02.08 / M03: recuperación y lectura local](docs/M02.08-M03-recuperacion-lectura.md)

### M02.08 / M03 — Evidencia de calidad

9 de diciembre de 2026: 425/425 pruebas Windows, cero incidencias de análisis; Android físico 3/3 persistencia v2 y 13/13 multimedia en las últimas ejecuciones, más 14/14 ZIP previamente acreditadas (30/30 acumuladas, no una sola ejecución). Rollback y lectura local aprobados con fixtures en Windows. Esquema v2 exportado; conservar v1 y v2. El estado corto posterior al bloque de consultas ya no incluye los cambios de este conjunto; hash del commit no informado. M02 no se considera cerrado para producción: falta coordinación global, recuperación ante interrupciones, cuotas, reparación y carga real; no se acreditó instalación integral en Android ni descarga desde Aura beh real.

### M03 — Consultas locales

Entregado para validación: consultas tipadas por snapshot activo de territorio, tramos, estaciones, categorías, búsqueda literal, ficha, fuentes, distancias y metadatos de imágenes. 10/10 pruebas nuevas aprobadas (435/435 acumuladas; análisis sin incidencias). Sin cambio de dependencias o esquema; no UI productiva ni descarga real. [Registro](docs/M03-consultas-catalogo.md).

### M03 / M07 — Conexión de servicios y presentación (entregada)

Coordinador de acceso al catálogo por instancia: serializa por exclusión las operaciones de instalación, rollback, Inicio y ficha; verifica disponibilidad local antes de consultar y conserva la identidad del snapshot. Ocho pruebas nuevas aprobadas (443/443 Windows). Vista previa `flutter run -t tool/catalog_preview.dart -d <ID_DEL_DISPOSITIVO>`: instala la fixture sintética existente en un directorio temporal exclusivo, consulta Inicio y ficha con el coordinador, cierra SQLite y elimina ese directorio antes de presentar los resultados. No usa ni altera el catálogo de producción. No incorpora nuevas dependencias, fuentes, SVG renderizados, autenticación o mapa real; no sustituye `lib/main.dart`. Pendiente evidencia del análisis corregido, políticas operativas, coordinación entre procesos, inventario real y presupuestos de producción.

- [M03 / M07: conexión del catálogo y presentación](docs/M03-M07-conexion-catalogo.md)

### M07.02 — Componentes y navegación flotante (validación funcional)

El propietario aprobó `flutter_svg` y especificó cápsula estilo iOS con desenfoque dinámico del contenido posterior. Versión fijada 2.5.1; resolución local confirmada por el propietario, conservar pubspec.lock en Git. `LuumTheme`, `LuumWordmark`, `LuumIcon`, `LuumHeader`, `LuumSearchBar`, `LuumNavigation` y `LuumShell` centralizan presentación. `BackdropFilter` con sigma 18, recorte redondeado, tinte translúcido y selector animado. Seis pruebas aprobadas, 449/449 Windows; vista previa ejecutada en Android en ambos temas. Dos incidencias de estilo en el último análisis, pendientes de evidencia posterior.

`flutter run -t tool/design_preview.dart -d <ID_DEL_DISPOSITIVO>` usa la fixture existente instalada en un almacén temporal exclusivo; presenta una copia de las consultas reales. Mapa e itinerarios son estados explícitamente no conectados. Sin fotos remotas, mapas ficticios, cambios de main.dart o servicios privados. Font del sistema hasta disponer de archivos y licencias locales. [Registro](docs/M07.02-componentes-navegacion.md).


### M02.09 / M07.03 — Flujo de instalación remota y refinamiento de vidrio (registro histórico)

`CatalogExplorationCoordinator.installPublished` enlaza inventario, descarga, segunda comprobación de publicación e instalación local con presupuesto comprimido explícito y política multimedia suministrada por el llamador. La cancelación se admite hasta comenzar la instalación; las operaciones de lectura/escritura del coordinador quedan excluidas durante todo el flujo. No hay garantía de publicación posterior a la última consulta ni exclusión interproceso. No hay cuotas globales, restauración tras rollback, recuperación de apagón o limpieza automática de huérfanos. Sin habilitar producción, sin nuevas dependencias ni cambios de esquema o backend.

La barra flotante reduce sigma de 18 a 14, superficie al 78% en ambos temas, selección imperial al 26%/34%, borde discreto y sombra suavizada. Texto activo semántico oscuro en claro y lila claro en oscuro; icono activo imperial en claro y dorado en oscuro. Un solo BackdropFilter; no se desenfocan iconos ni texto. Pruebas de composición sobre fondos extremos propuestas, no certificación visual ni rendimiento GPU. Validar en Android desplazando contenido detrás de la barra.

Línea base 449/449 Windows, Android 30/30 acumuladas anteriores; se proponen 8 pruebas de instalación publicada y 2 visuales, objetivo 459/459. No ejecutadas en el entorno de entrega. [Registro](docs/M02.09-M07.03-instalacion-vidrio.md).


### M07.04 / M04.01 — Componentes independientes y consultas de ventana (entregado)

Refactorización por archivo en `lib/core/design/components/`, tema en `luum_theme.dart` y composición en `layout/luum_shell.dart`. `luum_components.dart` conserva únicamente exportaciones de compatibilidad. Una sola navegación por shell. El vidrio preferido usa sigma 5, superficie 68%/60%, selección imperial 26%/40% (claro/oscuro); la variante para mapas, imágenes variables y preferencia de alto contraste usa superficie 78%. Mantiene un único BackdropFilter. Los componentes no importan servicios.

`GeoBounds` valida límites WGS84 finitos y representa cruce del antimeridiano. `CatalogExplorationCoordinator.viewport` consulta dos páginas acotadas de lugares del alcance y estaciones del tramo solicitado, con la misma identidad de instantánea y exclusión por instancia. No infiere accesos, rutas ni servicios de transporte. Todavía no incluye motor cartográfico, teselas, geometría de líneas, clustering ni optimización por cuadro. La comprobación de medios existente puede ser costosa; solicitar tras estabilizar la cámara. No cambia SQLite ni backend.

Última evidencia automatizada recibida: 449/449 Windows (dos infos de estilo en ese registro) y 30/30 Android acumuladas. M02.09/M07.03 propone 10 pruebas adicionales, sin log de aprobación disponible. M07.04/M04.01 añade 10 pruebas (1 visual, 7 de ventana y 2 de límites); objetivo conjunto 469/469, pendiente de ejecutar. Ajustes visuales observados y aprobados por el propietario; verificar variante de contraste en el teléfono. [Registro](docs/M07.04-M04.01-componentes-ventana.md).


### M07.04 / M04.01 — Evidencia y continuidad M04.02

El propietario confirma 469/469 pruebas Windows y una incidencia de estilo (`dangling_library_doc_comments`). Aprobación visual de la navegación y fluidez de animación. Se conserva la configuración de vidrio, sin cambios en el widget de navegación. Se corrige el comentario del archivo de exportaciones sin cambiar comportamiento.

M04.02 añade geometría GeoJSON completa del tramo publicado al resultado de `viewport`, manteniendo el ID de snapshot de las capas de puntos. No recorta ni simplifica la línea; el límite de filas es uno, no un presupuesto de memoria de geometría. `LuumMapContextPanel` independiente muestra los datos de la ventana sintética de prueba y distingue ausencia de datos. No dibuja mapa base, accesos ni rutas. Cuatro pruebas adicionales de servicio propuestas, objetivo 473/473, no ejecutadas en el entorno de entrega. Android 30/30 acumuladas previas; no se ha probado este bloque en Android. M02 aún no productivo, M05/M06 pendientes. [Registro](docs/M04.02-geometria-panel.md).


### M07.05 / M03 — Lectura interactiva y pantallas compositivas (validación funcional Windows)

9 de diciembre de 2026: 480/480 Windows confirmadas, incluidas las cuatro pruebas M04.02 y siete M07.05/M03; 30/30 Android acumuladas anteriores. Una info de estilo del controlador pendiente de corrección y nueva evidencia. La navegación, animación y vidrio aprobados permanecen intactos. Inicio, Mapa, ficha e itinerarios separados en screens/components, modelos de presentación y controlador; repositorio de lectura acotado al snapshot, filtros y búsqueda mediante SQLite, paginación y consulta de ficha bajo demanda. La demo mantiene un almacén sintético temporal mientras está montada; no modifica main.dart, backend, esquema ni dependencias. Persistencia productiva, motor cartográfico, autenticación, favoritos, itinerarios y sincronización pendientes. No ejecutado Flutter en el entorno de entrega. [Registro](docs/M07.05-M03-lectura-interactiva.md).


### M05.01 / M07.06 — Autenticación y sesión volátil (entrega pendiente de validación)

Línea base confirmada: 489/489 Windows, análisis cero el 10 de diciembre de 2026; 30/30 Android acumuladas de suites anteriores, no de este bloque. Último commit informado: `0c8f2af`. El propietario sustituyó el SVG de Mapa en su equipo; conservarlo. M02.10/M04.03 aprobados localmente; cierre operativo offline y motor cartográfico pendientes.

Se incorpora `PrivateJsonApiClient` al transporte Dio existente, HTTPS obligatorio, sin redirecciones, límites de 4096 bytes de JSON saliente y 16 KiB de respuesta leída; estados específicos por operación. M05.01 separa contrato de repositorio, mapeo de respuestas, sesión en memoria y controlador. Registro 202 no confirma creación; login, me y logout respetan contrato del respaldo Aura beh del 7 de diciembre. El token no llega a presentación. `tool/session_preview.dart` muestra registro, login, perfil y logout con repositorio sintético, sin modificar la vista de exploración ni el arranque de producción. No usar credenciales reales en la demo. No se añade almacenamiento seguro, dependencia, migración ni código de backend. 18 pruebas nuevas propuestas, objetivo 507/507; no se ejecutaron en el entorno de entrega. [Registro](docs/M05.01-M07.06-sesion-volatil.md).

### M05.01 validado / M05.02 — Cuenta opcional y exploración pública (10 de diciembre de 2026)

Evidencia del propietario: 507/507 Windows, `flutter analyze` sin incidencias tras M05.01. Android 30/30 acumuladas históricas, no de la sesión. Último commit conocido `0c8f2af`; cambios posteriores pendientes de registro. Se conservan los SVG de mapa sustituidos por el propietario.

Decisión funcional del propietario: autenticación opcional; Inicio, Mapa, búsqueda, fichas y catálogo público (incluida distribución offline cuando sea operativa) no dependen de sesión. Cuenta para guardar datos privados y sincronizarlos. No se decide aún persistencia de favoritos/itinerarios de visitante; no se implementa en este bloque.

Se integra la sesión sintética en `tool/design_preview.dart`: arranque directo en exploración, acceso voluntario desde Configuración, regreso al contenido y navegación sin sesión. Cerrar sesión no elimina el catálogo público. Se mantiene sesión volátil, sin credenciales reales, sin modificar arranque productivo, navegación, assets, backend ni SQLite. Tres pruebas widget nuevas propuestas (objetivo 510/510); no ejecutadas en el entorno de entrega. [Registro](docs/M05.02-cuenta-opcional.md).


### M05.02 validado / M05.03 — Caché privada de favoritos (10 de diciembre de 2026)

Evidencia del propietario: 510/510 Windows y análisis limpio tras cuenta opcional. Android 30/30 acumuladas históricas. Se conservan los cuatro SVG de Inicio y Mapa que el propietario sustituyó; esta entrega no los incluye. Último commit confirmado `0c8f2af`; pendientes cambios posteriores.

GET `/api/v1/me/favorites` se interpreta según respaldo Aura beh; caché SQLite privada v1 independiente del catálogo v2, archivo por UUID de cuenta y verificación de propietario, reemplazo transaccional, versiones exactas y tombstones preservados. Sesión opcional y volátil: se exige sesión válida solo para información privada y no se devuelven resultados de sesiones obsoletas. Panel de guardados en configuración de demo, actualización sintética y lectura local, no modifica navegación ni arranque productivo. No escribe favoritos remotos ni locales como visitante; no hay cola ni sincronización, almacenamiento seguro persistente, cifrado o política de respaldos. El presupuesto actual de transporte de 16 KiB no se eleva. Generación de código Drift requerida. 14 pruebas nuevas propuestas, objetivo 524/524; Flutter no ejecutado en el entorno de entrega. [Registro](docs/M05.03-favoritos-cache-privada.md).

El botón genérico se traslada a `core/design/components/luum_button.dart`; el nombre anterior se conserva como adaptador de compatibilidad sin implementación visual duplicada. El panel de demostración muestra hasta 20 referencias, sin truncar la copia SQLite.


### M05.03 validado / M05.04 — Intenciones privadas de favoritos (10 de diciembre de 2026)

524/524 pruebas Windows confirmadas, análisis sin incidencias después de eliminar import sin uso, esquema privado v1 exportado y commit `6185cd1` en main con árbol limpio. Android 30/30 acumuladas históricas. Se conservan los seis SVG de navegación editados por el propietario.

M05.04 propone migración privada aditiva v1 → v2: tabla `pending_favorite_operations`, sin modificar registros confirmados. Operación local POI `save`/`unsave` con UUID v4, destino público y versión de la copia conocida (0 solo al crear). Requiere snapshot previo; máximo 1000 pendientes por cuenta, una intención por destino, repetir conserva identidad. Refresh no borra ni modifica la cola. No hay envío de operaciones, resolución de conflictos, cancelación, escritura de eventos, almacenamiento seguro ni cifrado. La ficha cultural permite preparar copia, guardar o retirar localmente como usuario autenticado; visitante conserva exploración. El panel de perfil distingue inventario confirmado. La demo sigue siendo sintética; no se modifica producción, backend, catálogo público ni navegación. Once pruebas nuevas propuestas, objetivo 535/535, no ejecutadas en el entorno de entrega. Exportar esquema privado v2 después de validar. [Registro](docs/M05.04-favoritos-intenciones.md).


### M05.04 validado / M05.05 — Sincronización explícita de favoritos (10 de diciembre de 2026)

535/535 pruebas Windows confirmadas tras M05.04; dos infos de estilo (`use_null_aware_elements`, `prefer_initializing_formals`) corregidas en esta entrega, pendientes de análisis. Último commit informado `6185cd1`. Esquema privado v2 generado; exportación pendiente de evidencia. Android 30/30 históricas.

M05.05 envía una intención existente mediante POST `/api/v1/me/sync`, valida recibo y consulta inventario confirmado antes de retirar la intención en la misma transacción que reemplaza la copia. No altera otras intenciones ni cambia UUID por error. Un 409 queda pendiente, no se sobrescribe. Se conserva sesión opcional y se comprueba identidad de sesión en cada fase. La ficha incorpora acción manual de sincronización; demo sintética, sin cambios de navegación ni arranque productivo. Ocho pruebas propuestas, objetivo 543/543, no ejecutadas en el entorno de entrega. Sin migración adicional, dependencia o cambio del backend. Quedan pendientes resolución de conflictos, cola automática, persistencia segura y pruebas reales. [Registro](docs/M05.05-sincronizacion-favoritos.md).

### M05.05 validado / M05.06 — Cola de favoritos por lotes (10 de diciembre de 2026)

Evidencia del propietario: 543/543 pruebas Windows, análisis sin incidencias, esquema privado v2 exportado. Android 30/30 acumuladas de suites previas, no de este bloque. Último commit confirmado `6185cd1`; conservar los SVG modificados por el propietario.

M05.06 enumera la cola durable y procesa explícitamente hasta diez operaciones por acción, en orden determinista por UUID (no cronológico), con el mismo camino de confirmación individual. Detiene el lote en el primer error; los cambios ya confirmados no se revierten, los pendientes conservan su UUID. No se reintenta automáticamente ni se resuelve 409. Perfil de demo muestra inventario confirmado y pendientes por separado, con una acción para procesar el lote. Siete pruebas adicionales propuestas, objetivo 550/550; no ejecutadas en este entorno. Sin cambios de esquema, navegación, dependencias ni backend. [Registro](docs/M05.06-cola-favoritos.md).

### M06.02 — Detalle de itinerarios (10 de diciembre de 2026)

El propietario informó ejecución de M06.01 sin errores ni avisos y vista previa exitosa; el conteo exacto no está disponible. Última evidencia numérica: 550/550. Objetivo acumulado si se ejecutan ambas entregas: 564. Detalle GET `/api/v1/me/itineraries/:id` validado contra `src/modules/users/presentation/http/personal.ts` y `migrations/0016_personal.sql` del respaldo de 7 de diciembre. Respeta orden, UUID, fechas, versiones y referencias de eventos. No afirma rutas ni nombres no resueltos. Consulta únicamente remota (demo sintética), sin caché de detalle ni cambios de esquema. Pantalla compositiva, controlador separado y navegación intacta. Cinco pruebas nuevas no ejecutadas aquí. Exportación del esquema privado v3 sigue pendiente de evidencia. [Registro](docs/M06.02-detalle-itinerarios.md).


### M06.02 validado / M06.03 — Borradores locales y editor inicial (10 de diciembre de 2026)

564/564 Windows confirmadas; un info de inicialización formal en ItineraryService, corregido en el código propuesto, pendiente de análisis. Android 30/30 históricas. Último commit conocido `6185cd1`. La exportación privada v3 no está confirmada; conservar v1–v3 y exportar v3 antes de reemplazar el esquema si falta.

M06.03 incorpora esquema privado v4 aditivo para borradores con identidad local, nombre y fechas opcionales, hasta 50 por cuenta; sin versión remota. Migración v1/v2/v3 conserva favoritos, cola e inventario. Se comparte generador UUID y campo de texto, no se modifica navegación, assets ni backend. Editor y lista de borradores en Itinerarios de demo, separados de confirmados; requiere sesión válida solo para datos privados. No hay envío, paradas, edición de itinerarios confirmados ni eliminación de borradores todavía. Ocho pruebas propuestas, objetivo 572/572, no ejecutadas en este entorno. [Registro](docs/M06.03-borradores-editor.md).

### M07.07 — Inicio editorial y medios del catálogo

M06.03 confirmado por el propietario: 572/572, análisis limpio y esquema privado v4 exportado. M07.07 reutiliza el encabezado, la marca horizontal original, el buscador y una única tarjeta cultural adaptable. Se leen las portadas aprobadas de la misma instantánea SQLite y se resuelven sus objetos locales por SHA-256; no se consultan URL ni se inventan fotos o descripciones. La vista de prueba sigue marcada como sintética (su WebP mide 3 × 2). Cinco pruebas adicionales propuestas, objetivo 577/577, pendientes de Flutter. Sin cambios de esquemas, dependencias, SVG, navegación ni backend. [Registro](docs/M07.07-inicio-editorial.md).


### M07.07 validado / M07.08 — Inicio interactivo y búsqueda (10 de diciembre de 2026)

577/577 Windows confirmadas por el propietario y análisis sin incidencias; esquema privado v4 exportado. Android 30/30 acumuladas de suites anteriores, no de este bloque. Último commit informado `6185cd1`, cambios posteriores sin registro. M07.08 añade tarjeta pulsable completa y adaptable, formato compacto en búsquedas y filtros, rango de resultados y paginación exacta por una fila adicional en la misma instantánea. Búsqueda literal con plegado de vocales españolas precompuestas y ñ distinta de n. Se conserva el diseño de navegación y los recursos editados por el propietario. Seis pruebas nuevas propuestas, objetivo 583/583, no ejecutadas en Flutter aquí. No hay cambios de esquema, dependencia, SVG, backend ni arranque productivo. Continúa la demo sintética y faltan contenido publicado, tipografías locales, agenda y cierre operativo. [Registro](docs/M07.08-inicio-interaccion-busqueda.md).

### M07.09b/c — Encabezado flotante y búsqueda explícita (10 de diciembre de 2026)

Última ejecución del propietario: análisis sin incidencias, 585 pruebas aprobadas y dos fallidas (reapertura/cierre de búsqueda en ambos temas; toque fuera del viewport). Última suite completamente aprobada: 583/583. M07.09c ancla la lista al inicio únicamente al abrir la búsqueda explícitamente, antes de expandir el encabezado y enfocar el campo. La recuperación del header compacto no altera por sí misma la posición de la lista. Se conserva consulta y resultados, navegación y recursos. Las pruebas exigen que la lupa sea pulsable, retorno compacto a mitad de lista, posición inicial tras abrir, campo visible, texto conservado y cierre efectivo. Objetivo 587/587, pendiente de Flutter. No modifica servicios, dependencias, esquemas ni backend. [Registro](docs/M07.09-header-flotante.md).

### M07.09c validado / M07.10-M05 — Favoritos en Inicio y preparación tipográfica (10 de diciembre de 2026)

Evidencia del propietario: 4/4 pruebas de header, 587/587 acumuladas Windows y análisis sin incidencias. Android 30/30 históricas. Último commit informado `6185cd1`. M07.10 añade una proyección de inventario privado y pendientes compartida por las tarjetas de Inicio, sin consulta individual por tarjeta; guardado y apertura son acciones independientes. Visitante sigue explorando y puede acceder voluntariamente a su cuenta. Guardado local y sincronización explícita, sin cambios de esquema, backend, recursos gráficos o navegación. Las dos lecturas del inventario se serializan por instancia, no son una única transacción del almacén. Preparación optativa de tipografías locales mediante `LUUM_LOCAL_FONTS`, sin fuentes empaquetadas. Cuatro pruebas nuevas propuestas, objetivo 591/591, no ejecutadas aquí. [Registro](docs/M07.10-M05-favoritos-inicio-tipografia.md).

### M07.11 / M03 — Isotipo y selector de municipio

Entrega preparada sobre la línea base 591/591. La selección no cambia de paquete ni de sistema/tramo; se limita a los municipios de la instantánea activa (hasta 100 según el contrato de lectura vigente). No requiere sesión ni modifica la navegación o el esquema. Tres pruebas nuevas pendientes de ejecución.

### M07.11 validado / M02.11-M07.12 — Consulta de contenido sin conexión

594/594 pruebas Windows y análisis limpio, commit `6deb6cb` confirmado. Se incorporaron las ocho fuentes TTF y sus licencias originales, selector territorial e isotipo. M02.11 añade lectura explícita del alcance activo tras comprobación local de referencias y medios. Configuración muestra versión activa, anterior, máximo histórico, recuentos y tamaño del ZIP original; no estima uso de disco ni certifica publicación remota. Disponible sin cuenta. No se cambia el puntero, no se descarga ni elimina contenido; la aplicación de producción sigue sin habilitar instalaciones. La demo sigue siendo sintética y temporal. Ocho pruebas nuevas propuestas, objetivo 602/602, no ejecutadas en Flutter aquí. Sin dependencias, migraciones, cambios de SVG o backend. [Registro](docs/M02.11-M07.12-estado-offline.md).

### M02.11 validado / M02.12–M07.13 — Consulta de publicación

602/602 pruebas Windows y análisis limpio confirmados. Se añade consulta explícita de inventario público reutilizando OfflinePackageRemoteDataSource, limitada al alcance actual, con comparación de identidad/versiones frente al estado local comprobado (BigInt y máximo histórico). Los demás alcances se contabilizan, sin permitir seleccionarlos. Configuración muestra disponibilidad, tamaño ZIP y fecha UTC; distingue ausencia de publicación y fallo de consulta. Demo sintética, no hay descarga ni activación, no se acredita coincidencia de hash remoto. Nueve pruebas propuestas, objetivo 611/611; Flutter no disponible aquí. Sin cambios de SVG, fuentes, esquema, dependencias ni backend. [Registro](docs/M02.12-M07.13-publicacion-offline.md).

### M02.12 validado / M02.13–M07.14 — Recarga del catálogo activo

611/611 pruebas Windows y análisis limpio confirmados por el propietario. La recarga explícita desde Configuración abre un nuevo contexto de lectura para Inicio y Mapa, fijado al mismo paquete; invalida resultados anteriores y restablece filtros. Se comprueba nuevamente el activo antes de exponer las proyecciones, sin transacción conjunta ni exclusión entre procesos. Demo sintética, sin descarga ni activación desde interfaz. Seis pruebas propuestas, objetivo 617/617, no ejecutadas aquí. Sin cambios de SVG, fuentes, navegación, esquema, dependencias o backend. [Registro](docs/M02.13-M07.14-recarga-catalogo.md).

### M02.13 validado / M02.14–M07.15 — Actualización desde Configuración (demo)

617/617 pruebas Windows confirmadas por el propietario; un info de inicialización formal pendiente de corrección. Android 30/30 históricas. Actualización explícita de v1 a v2 sintética, reutilizando inventario, descarga, verificación, instalación y cola de recarga; conserva ID de paquete, muestra progreso y admite cancelar antes de instalar. Distingue fallo de recarga de instalación confirmada. No hay cambios de esquema, SVG, fuentes, navegación, dependencias ni backend. Cinco pruebas propuestas, objetivo 622/622, no ejecutadas aquí. [Registro](docs/M02.14-M07.15-actualizacion-demo.md).

### M02.14 validado / M02.15–M07.16 — Continuidad de la actualización al navegar

622/622 pruebas Windows y análisis sin incidencias confirmados por el propietario, incluido el ajuste de inicialización formal. Se traslada la propiedad del controlador de publicación a la raíz de composición: consulta, oferta, progreso, cancelación y resultado sobreviven a la salida de Configuración dentro de la misma instancia. El panel solo observa y ejecuta acciones. El cierre de la raíz espera la operación y la cola de exploración antes de cerrar el almacén. No hay servicio de fondo del sistema operativo ni persistencia de progreso tras cerrar el proceso. Cuatro pruebas de widgets propuestas, objetivo 626/626, pendientes de ejecución en Flutter. Sin cambios de dependencias, esquemas, SVG, navegación o backend. [Registro](docs/M02.15-M07.16-continuidad-actualizacion.md).
