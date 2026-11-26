# Checklist real del proyecto

Estado actualizado el 24/11/2026. La fuente de verdad es `README.md` y `PROGRESO.md`.

## Reparación completada

- [x] Estructura Flutter válida: hosts nativos, `web/`, `test/`, `analysis_options.yaml` y `.metadata`.
- [x] `pubspec.yaml` con dependencias reales y mínimos coherentes (Flutter >=3.47.0 / Dart >=3.13.3).
- [x] `lib/main.dart` reescrito y compilable (inyección de servicio/configuración para tests).
- [x] Servicio de hardware real con stub honesto para web.
- [x] CPU/RAM/GPU nativos vía `easy_monitoring` (GPU solo si `available`).
- [x] Batería vía plugin de plataforma; sin sensor se muestra `N/D`, nunca `0 %`.
- [x] Disco vía `disk_space_plus` en móvil y comandos del SO en escritorio.
- [x] Red desde contadores del SO con cálculo de tasa por segundo; `TrafficStats` en Android y `/proc/net/dev` como fallback.
- [x] Hilos de CPU en Android desde `Runtime.availableProcessors()` cuando el plugin no los reporta.
- [x] Sin errores pegajosos ni métricas antiguas re etiquetadas como actuales.
- [x] Web y lecturas fallidas muestran `N/D` en lugar de `0.0 %`.
- [x] Configuración persistente real con `SharedPreferences`, incluido tema claro/oscuro/sistema aplicado antes del primer frame.
- [x] Nombre `Hardware Monitor Flutter` en Android, iOS, web, macOS, Linux y Windows.
- [x] Selector local de hasta 5 dispositivos.
- [x] Ajustes: nombre, intervalo, ocultar valores, ahorro de batería y bloqueo.
- [x] Ocultar/bloquear enmascara también GPU, info del sistema y actividad.
- [x] El primer evento del stub web ya no se pierde.
- [x] Panel de actividad con lecturas recientes (máximo una cada 10 s), avisos por umbrales sin duplicados tras errores, y red visible aunque falle el plugin de CPU/RAM.
- [x] UI responsive y uso de `material_ui`.
- [x] Archivos rotos antiguos convertidos en exports de compatibilidad.
- [x] Pruebas widget, preferencias, stub web y lectura real de disco.
- [x] Workaround de cachés Kotlin para Android en Windows.

## Verificaciones superadas

- [x] `flutter analyze` → sin problemas.
- [x] `flutter test` → 12/12 pruebas, incluido el fallback GKI del POCO F7, falsos positivos de codenames, tema y actividad.
- [x] `flutter build web --release`.
- [x] `flutter build windows --release`.
- [x] `flutter build apk --debug`.

## No implementado / fuera de alcance

- [ ] Cifrado AES o cualquier cifrado de datos.
- [ ] Monitorización de dispositivos remotos (los 5 dispositivos son solo etiquetas locales).
- [ ] Sincronización o autorización entre equipos.
- [ ] Métricas nativas en la web del navegador.
- [ ] Compilación verificada de macOS, iOS y Linux desde este entorno.
- [ ] Lectura de temperatura, voltios o sensores avanzados.

## Aviso sobre documentación anterior

Los porcentajes de avance, supuestas encriptaciones, "100% listo", `flutter_web_view_chrome` y `public/index.html` mencionados en documentos antiguos eran incorrectos. Esos archivos se conservan como referencia histórica, pero no describen el estado actual.
