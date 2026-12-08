# Lúum

Aplicación móvil de exploración turística, cultural y territorial vinculada a la red ferroviaria. El piloto se orienta al Tren Maya. Lúum es un cliente independiente de Aura beh, su backend de distribución y sincronización.

## Estado

Versión inicial: `0.1.0+1`. Entrega M01.01 cerrada (commit local `89d1643`, 8 de diciembre de 2026); M01.02 en curso. DM-08 prioriza servicios antes de presentación. La interfaz actual es una pantalla técnica de arranque, no el Inicio definitivo.

## Entorno de referencia

- Flutter 3.50.2 stable; Dart 3.14.2.
- Android SDK 36 (build-tools 36.0.0), NDK 28.2.13676358, Gradle 9.5.0 (validados durante la preparación del entorno; la configuración generada del proyecto prevalece).
- JDK detectado por Flutter: 21.0.10. La ejecución directa de Gradle en el proyecto de prueba informó JDK 17.0.19.
- Windows, PowerShell, VS Code y Git.
- Plataforma inicial: Android. Identificador: `mx.aurabeh.luum`.

## Ejecución y calidad

Desde la raíz del repositorio, con el SDK instalado y un dispositivo Android autorizado:

```powershell
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run -d <ID_DEL_DISPOSITIVO>
```

Sustituir `<ID_DEL_DISPOSITIVO>` por el identificador real. Para terminar la sesión de depuración, pulsar `q`.

No se requiere conectar Aura beh para ejecutar esta versión. No incluir credenciales, tokens, claves de firma ni datos privados en Git. Mantener `pubspec.lock` versionado.

## Documentación

- [Arquitectura](docs/arquitectura.md)
- [Decisiones](docs/decisiones.md)
- [Bitácora](docs/bitacora.md)
- [MCF-01: cobertura funcional y contratos](docs/MCF-01.md)

El desarrollo sigue PRISMA y las reglas técnicas del proyecto. Se trabaja por incrementos verificables, con registro paralelo de decisiones y resultados. Los cambios de arquitectura, stack, alcance y contratos públicos requieren aprobación del propietario.
