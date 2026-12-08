# Arquitectura móvil de Lúum

Fecha de referencia: 2026-12-08. Esta es la base aprobada (DM-01 a DM-07), no una descripción de módulos ya implementados.

## Principios

- Modularidad por dominios y funcionalidades; responsabilidades explícitas y reutilización antes de duplicar código.
- Offline First: SQLite será la fuente principal de consulta de las pantallas; Aura beh distribuirá contenido y sincronizará cambios. La app no accede directamente a PostgreSQL.
- Separación de contenido público y datos privados por cuenta. Persistencia de operaciones privadas pendientes, reintentos idempotentes y tratamiento explícito de conflictos según el contrato del backend.
- Independencia de los repositorios móvil y backend. Construcción independiente de BinMap, sin reutilización de sus entregables ni código.

## Flujo de responsabilidades previsto

```text
Pantallas y componentes de presentación
                 |
Controladores / gestión de estado
                 |
       Repositorios por dominio
             /       \
      SQLite local    Cliente REST -> Aura beh
```

Las pantallas componen componentes; no ejecutan SQL ni llaman directamente a la API. Las fuentes de datos y los repositorios encapsulan sus responsabilidades. Las instalaciones de paquetes deberán verificar integridad y versión, y ser atómicas, recuperables e idempotentes. Los datos geográficos utilizarán WGS84 conforme a los contratos aplicables; las consultas locales deben evitar bloquear la interfaz.

## Estado real y pendientes

Implementado en M01.01: aplicación mínima Flutter para Android y prueba de arranque. El proyecto generado utiliza `material_ui`; no se han incorporado bibliotecas adicionales para dominios, persistencia, red o mapas.

Por implementar: estructura modular concreta, sistema de diseño centralizado, navegación, persistencia, distribución offline, comunicación REST, autenticación y sincronización. Riverpod, Drift, Dio, go_router, flutter_svg, flutter_secure_storage y MapLibre son candidatos; sus versiones y adopción no están aprobadas por este documento.

La dirección de diseño contempla Inicio, Mapa e Itinerarios y recursos visuales propios. Las decisiones visuales vigentes se conservan en la documentación de continuidad de diseño; esta nota no las sustituye.

## Orden de construcción

| Incremento | Objetivo |
|---|---|
| M00 | Preparación técnica |
| M01 | Fundación móvil |
| M02 | Núcleo Offline First |
| M03 | Inicio |
| M04 | Mapa |
| M05 | Usuarios y guardados |
| M06 | Itinerarios |
| M07 | Validación integral |

Cada entrega contempla construcción, calidad y registro. No se modifica el backend por defecto; cualquier necesidad de cambio debe justificarse y aprobarse.
