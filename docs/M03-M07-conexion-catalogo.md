# M03 / M07 — Coordinación de acceso y vista previa de datos

Línea base confirmada: 435/435 Flutter Windows, cero incidencias; Android 30/30 acumuladas en suites previas.

## Contrato

`CatalogExplorationCoordinator` concentra instalación, rollback, Inicio y ficha en una instancia por almacén privado. Rechaza solapamientos (no encola). La base y el directorio son propiedad del llamador; el acceso directo paralelo por otro instalador/lector queda fuera de esta garantía. No hay exclusión interproceso. Antes de servir cada lectura compuesta comprueba el snapshot activo mediante `checkActive`; el costo de verificar los medios por lectura debe evaluarse antes de habilitar producción. Las consultas posteriores usan `expectedPackageId` para rechazar cambios de head. El resultado Inicio distingue falta de head y ausencia de coincidencias, y la ficha distingue ausencia de lugar y selección obsoleta. Las listas auxiliares se limitan a las primeras 100 filas por colección, sin pretender totalidad. No se lee el contenido de archivos para presentación.

## Vista ejecutable aislada

`tool/catalog_preview.dart` instala el ZIP v1 sintético de las pruebas previas, consulta los servicios, cierra la DB y elimina únicamente su directorio temporal exclusivo antes de mostrar Inicio y ficha. El resultado en pantalla es una copia local inmutable para demostración, no una sesión conectada. Tema claro/oscuro con los tokens existentes; tipografía del sistema y texto de marca provisional; sin SVG, imágenes, mapa o contenido real. No modifica arranque, base de producción, dependencias ni contrato Aura beh.

## Calidad

8 pruebas nuevas aprobadas en Windows: ausencia/página vacía, composición Inicio, composición ficha, actualización obsoleta, rollback, exclusión, recuperación tras error y ficha ausente. 443/443 Windows confirmadas. El análisis informó 11 diagnósticos derivados de la colisión de State; la entrega M07.02 incluye import selectivo. La salida del análisis posterior no se ha aportado. No se ejecutó Dart en el entorno de entrega. Validar en Windows y abrir la vista en Android. Sin certificación de cuotas, carga, cancelación, recuperación ante apagones, integridad interproceso o instalación remota real.
