# Arquitectura móvil de Lúum

Fecha de referencia: 2026-12-08. Esta es la base aprobada (DM-01 a DM-08), no una descripción de módulos ya implementados.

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
     Servicios / casos de uso (cuando proceda)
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

## Orden de construcción — revisión DM-08

| Incremento | Objetivo |
|---|---|
| M00 | Preparación técnica (cerrado) |
| M01 | Fundación arquitectónica e infraestructura (M01.01 cerrado; M01.02 en curso) |
| M02 | Persistencia y distribución Offline First |
| M03 | Servicios territoriales, ferroviarios y culturales |
| M04 | Servicios de exploración y cartografía |
| M05 | Autenticación y favoritos |
| M06 | Itinerarios y sincronización |
| M07 | Sistema de diseño, navegación, pantallas y aceptación integral |

La presentación funcional comienza después de validar los servicios correspondientes; la pantalla mínima existente sigue siendo un arnés de prueba. No posponer seguridad, rendimiento, accesibilidad, calidad, registro u operaciones de validación hasta M07. Los servicios pueden probarse con fixtures aisladas, clientes de prueba y dispositivos sin maquetar pantallas finales. Los módulos crecen por responsabilidad real, no por directorios vacíos. Mantener contratos REST y esquema local alineados sin copiar automáticamente el DER de PostgreSQL.

La matriz [MCF-01](MCF-01.md) establece cobertura, bloqueos y criterios propuestos. Las decisiones de librerías, proveedor cartográfico, publicación y cambios de contrato siguen sujetas a revisión y aprobación. Cada incremento sigue PRISMA. No modificar el backend por defecto.
