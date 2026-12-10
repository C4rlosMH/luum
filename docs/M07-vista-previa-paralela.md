# M07 — Previsualización paralela (propuesta, no integración productiva)

`flutter run -t tool/visual_preview.dart -d <ID_ANDROID>` abre una maqueta local navegable de Inicio, Mapa e Itinerarios. No reemplaza lib/main.dart ni el arranque actual. Se mantiene Android First; no se altera DM-08 para servicios reales.

Aplica decisiones visuales documentadas en Luum_Continuidad_Diseno.md: paleta aprobada, encabezado de dos niveles, cápsula inferior flotante, jerarquía editorial y panel contextual. Los patrones, pictogramas, medidas, tonos auxiliares y fuente del sistema son provisionales; los recursos de iconografía y fuentes definitivas no se han incorporado. No hay mapa, fotos, lugares, tiempos, rutas, geolocalización ni datos reales ficticios. Los únicos controles activos son las tres pestañas; filtros, búsqueda y ajustes son referencias no funcionales. Estado de diseño, no validación de accesibilidad, calidad visual o rendimiento.

No incorpora dependencias, base de datos, servicios ni cambios al punto de entrada. Se prepara para evaluación en dispositivo; Dart y Android de esta maqueta no han sido ejecutados por el asistente. No presentar como pantalla final aprobada. Revisar tamaño de texto, safe area, contraste y composición antes de consolidar componentes.
