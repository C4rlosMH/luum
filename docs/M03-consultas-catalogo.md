# M03 — Consultas locales para presentación

Base 425/425 Windows; Android 30/30 acumuladas. Se amplía `ActiveCatalogReader` sin nuevas dependencias ni cambios de esquema. Los resultados son tipados y paginados (1–100); identidad de paquete y versión en todas las páginas. La consulta de head y datos ocurre en la misma transacción. `expectedPackageId` opcional rechaza head cambiado o ausente; debe usarse al encadenar páginas y fichas.

Incluye municipios y estado, categorías activas, tramos, estaciones en orden editorial, búsqueda literal por nombre/slug y filtros exactos, ficha cultural, fuentes, distancias geodésicas y metadatos de variantes con atribución. No hay ranking, FTS, plegado de acentos, rutas de acceso, geometría de mapa ni lectura directa de archivos. Los `LIKE`/comodines no forman parte de la búsqueda; argumentos SQL parametrizados. No infiere acceso ni operación. El lector no valida vigencia remota, integridad de medios ni disponibilidad: coordinación previa necesaria.

10/10 pruebas nuevas aprobadas (435/435 acumuladas) y análisis sin incidencias, según la ejecución del propietario. Se reutiliza la fixture sintética del instalador. Ejecución Dart confirmada en Windows. Commit del bloque pendiente de confirmación. No cambia el arranque ni autoriza producción. `flutter_svg` continúa pendiente de aprobación; no se añade.
