# Registro de decisiones técnicas

Responsable de aprobación: propietario del proyecto. Fecha de aprobación: 2026-12-08. Estado de DM-01 a DM-08: aprobadas expresamente en conversación. DM-08 revisa la secuencia de DM-04 sin revocar las demás decisiones.

| ID | Decisión | Justificación y consecuencia |
|---|---|---|
| DM-01 | Arquitectura modular por dominios | Separar responsabilidades y facilitar mantenimiento y pruebas; los módulos concretos se incorporan cuando sean necesarios. |
| DM-02 | Offline First desde los fundamentos | Mantener utilidad sin conectividad; SQLite será la fuente local de consulta y se requiere gestión de paquetes y versiones. |
| DM-03 | Sincronización idempotente de escrituras privadas | Evitar duplicados y pérdida de cambios durante reintentos; se respeta el contrato real de Aura beh y se gestionan conflictos explícitamente. |
| DM-04 | Orden constructivo M00–M07 | Validar fundamentos antes de ampliar funciones; el orden original fue revisado por DM-08; consultar arquitectura.md. |
| DM-05 | Repositorio móvil independiente | Separar evolución y control de versiones de Lúum y Aura beh. La ubicación local aprobada es `Q:\Aura Beh\luum`. |
| DM-06 | Android como plataforma inicial | Validar con el entorno Windows y el dispositivo físico disponible, preservando la posibilidad de incorporar iOS posteriormente. |
| DM-07 | Identificador `mx.aurabeh.luum` | Identidad técnica propia de la aplicación; namespace y applicationId coinciden en la configuración Android observada. No implica reserva del identificador en Google Play. |

| DM-08 | Servicios antes de presentación | Aprobada el 2026-12-08. Contratos, infraestructura, persistencia, repositorios, servicios y pruebas preceden a pantallas funcionales. No crear endpoints redundantes. La matriz MCF-01 justifica cambios de contrato y los somete a aprobación. Se conserva el diseño conceptual aprobado. |

## Control de cambios

Registrar nuevas decisiones con fecha, estado, problema, alternativas razonables, justificación, consecuencias y riesgos cuando corresponda. Las decisiones aprobadas no se modifican sin el procedimiento de aprobación aplicable. Las bibliotecas candidatas, cartografía y convenciones detalladas se evaluarán en sus incrementos respectivos.

Las propuestas operativas menores no se presentan como nuevas decisiones arquitectónicas aprobadas. No se han aprobado por separado versiones de bibliotecas externas mediante este registro.

### DM-09 — Motor HTTP encapsulado

- **Estado:** Aprobada.
- **Fecha:** 8 de diciembre de 2026.
- **Decisión:** Adoptar Dio como motor HTTP encapsulado mediante ApiClient y DioApiClient.
- **Versión instalada:** Dio 5.11.1.
- **Justificación:** Centralizar la comunicación REST, configuración, clasificación de errores y futuras descargas de paquetes offline.
- **Restricciones:** Los servicios de negocio no dependerán directamente de Dio. Las políticas de sincronización, seguridad y reintentos permanecerán bajo control de Lúum.
- **Evidencia:** 28 pruebas específicas del cliente HTTP aprobadas e integración satisfactoria con Aura beh real.

### DM-10 — Tecnología de persistencia relacional

- **Estado:** Aprobada.
- **Fecha:** 8 de diciembre de 2026.
- **Decisión:** Adoptar Drift como biblioteca de persistencia relacional sobre SQLite.
- **Justificación:** Consultas tipadas, transacciones, migraciones verificables, ejecución nativa y facilidad de pruebas automatizadas.
- **Restricciones:** Drift permanecerá encapsulado en la infraestructura de datos. Los servicios y modelos de negocio no dependerán directamente de la biblioteca.
- **Implementación:** Pendiente de M02.04, incluyendo comprobación de compatibilidad, resolución de dependencias y validación del entorno.
- **Referencia:** M02.03-diseno-persistencia.md.

## DM-12 — Motor de descompresión estricta mediante zlib y Dart FFI

**Fecha:** 9 de diciembre de 2026.

**Estado:** Aprobada por el propietario. Implementación pendiente.

**Decisión:** Incorporar zlib mediante una interfaz nativa encapsulada con Dart FFI para acreditar la finalización estricta de los flujos DEFLATE.

**Justificación:** El diagnóstico del auditor actual confirmó seis aceptaciones indebidas entre nueve casos inválidos.

**Restricciones:** Versión controlada, procedencia verificable, compilación reproducible, memoria acotada, liberación determinista de recursos y validación en Windows y Android.

**Referencia:** [DM-12 — Registro técnico](DM-12-zlib-ffi.md).