# PROGRESO.md

## Objetivo general

Reparar el proyecto Flutter `monitorHardwareFlutter`, que estaba incompleto y no compilaba, hasta dejar una aplicación funcional, honesta con sus datos y verificable con análisis, pruebas y builds.

## Funcionalidades terminadas

- Estructura Flutter válida para web, Android, iOS, Windows, macOS y Linux.
- Reemplazo de APIs inventadas por dependencias reales verificadas.
- Servicio de métricas nativo (`HardwareService`):
  - RAM/GPU reales con `easy_monitoring`, y CPU global en escritorio e iOS. En Android se calcula la CPU global desde `/proc/stat` si el sistema permite leerlo; en caso contrario se muestra el uso real del proceso como `App:`, con la carga global marcada `N/D`.
  - Batería con `system_monitor_kit` / `battery_plus`; sin sensor se muestra `N/D`.
  - Disco con `disk_space_plus` en móvil y comandos del SO en escritorio.
  - Red con contadores del sistema operativo y cálculo de tasa; en Android usa `TrafficStats` porque `/proc/net/dev` está bloqueado desde Android 10.
  - Número de hilos en Android desde `Runtime.availableProcessors()` cuando `easy_monitoring` no lo informa.
  - Stub web que muestra `N/D` en lugar de inventar cifras.
  - Resolución de identidad de CPU en Android desde `ro.soc.model` (canal nativo), `/proc/cpuinfo` y `android.os.Build` cuando `easy_monitoring` devuelve `Unknown CPU` (caso POCO F7 / Snapdragon 8s Gen 4). Los codenames de plataforma (`sun`, `crow`, …) se tratan como ambiguos y nunca se traducen a un SoC concreto.
  - Errores por lectura, sin mensajes pegajosos ni muestras antiguas reutilizadas.
- Configuración persistente real con `SharedPreferences`, con tema claro, oscuro o del sistema cargado antes del primer frame.
- Iconos para identificar las acciones y cinco colores de énfasis configurables y persistentes, aplicados a los temas claro y oscuro.
- Tarjetas de métricas con ancho acotado individualmente y altura igual a la tarjeta más alta de cada fila.
- UI funcional y responsive: métricas, actividad con lecturas recientes limitadas a una cada 10 s (alertas primero, sin alertas falsas tras errores), información del sistema, ajustes y selector de hasta 5 dispositivos locales.
- Nombre de la aplicación cambiado a `Hardware Monitor Flutter` en todas las plataformas.
- Ocultación y bloqueo de valores en toda la UI (métricas, GPU, info del sistema y actividad).
- Exports de compatibilidad para las rutas antiguas.
- Pruebas automatizadas: widget, preferencias, stub web, lectura real de disco y fallback de CPU del POCO F7.
- Corrección de documentación principal, checklist y avisos en documentos históricos.
- Revisión adversarial en cuatro rondas. La última detectó problemas medios (actividad inundada y red oculta si falla CPU/RAM), corregidos y reverificados; no quedan hallazgos bloqueantes.

## Verificación actual

- Verificación de la entrega Android: análisis sin avisos y 18/18 pruebas superadas.
- Verificación posterior en Windows: se regeneró `.dart_tool/package_config.json` con el SDK local después de que WSL escribiera sus rutas. Análisis sin avisos y 18/18 pruebas superadas.
- `flutter build web --release`: correcto.
- `flutter build windows --release`: correcto.
- `flutter build apk --debug`: correcto. APK instalada y panel con métricas visible en un arranque en frío del emulador Android 15.
- `flutter build apk --release`: correcto. Instalada en el POCO F7 (Android 16); marca detectada: `Qualcomm Snapdragon 8s Gen 4 (SM8735)`. Se observó el uso de la app variar de 30,83 % durante el arranque a 1,80 % con el panel en reposo.
- `flutter build linux --debug` y `flutter build linux --release`: correctos en Debian 12 x64 bajo WSL 2. Se comprobó la carga de bibliotecas y la apertura de la ventana release en WSLg.
- La versión debug actual abrió en WSLg con `GDK_BACKEND=x11 LIBGL_ALWAYS_SOFTWARE=1` y se mantuvo 12 s sin repetir el error de batería. No se confirmó la causa del cierre gráfico original.

## Tarea que se está ejecutando

Ninguna. Se verificó la identificación del procesador y la lectura del uso de CPU del proceso en el POCO F7 físico.

## Funcionalidades pendientes (fuera del alcance solicitado)

- Cifrado de datos.
- Monitorización remota/sincronización entre dispositivos.
- Métricas nativas en web.
- Compilación en macOS e iOS; validación de sensores en Linux fuera de WSL.
- Sensores avanzados (temperatura, voltaje, ventiladores).

## Problemas conocidos

- `easy_monitoring 0.1.2` es una versión temprana; la GPU puede no estar disponible en algunos equipos y en Android suele devolver `Unknown CPU` como marca. La app aplica un fallback real, pero el nombre comercial exacto depende de lo que exponga `ro.soc.model`, `/proc/cpuinfo` o `Build.HARDWARE` en cada firmware.
- El POCO F7 no expone la carga global de CPU a Hardware Monitor. El porcentaje `App:` mide únicamente la actividad de Hardware Monitor; 100 % equivale a un hilo lógico ocupado.
- La red no está disponible en web ni iOS; la primera lectura siempre muestra tasa `0` hasta tener dos muestras. En Android se usa `TrafficStats`, que devuelve contadores acumulados desde el arranque.
- Los 5 dispositivos del selector son etiquetas guardadas localmente: no representan equipos remotos conectados.
- Flutter avisa de que `device_info_plus` y `system_monitor_kit` todavía usan el Kotlin Gradle Plugin. Se añadió `kotlin.incremental=false` en `android/gradle.properties` por fallos de cachés Kotlin en Windows.
- En firmware atípico que solo exponga el fabricante (`Qualcomm Technologies, Inc`) sin ID de SoC, ese texto real puede mostrarse como marca del procesador. No ocurre en el POCO F7 porque `ro.soc.model` aporta `SM8735`.
- Los archivos `public/`, `assets/tiles.json`, `assets/splashscreen.css`, los scripts `.bat`/`.ps1` y los documentos `*_SUMMARY.md` antiguos son referencias históricas, no recursos usados por la app.
- El build release de Android usa la firma debug del template; hace falta configurar signing propio antes de publicar.
- En Linux se consulta UPower a través de `battery_plus` sin pedir el modo de ahorro, que el plugin no implementa. Si no hay batería disponible, la tarjeta muestra `N/D`. Windows y WSL requieren cachés de Flutter separadas.

## Decisiones técnicas importantes

- No parchear el código original: estaba basado en APIs inexistentes (`Platform.openProcess`, `wmiConnect`, `popen`, etc.) y se reescribió por completo.
- Usar `material_ui` en lugar de `flutter/material.dart` por la deprecación en Flutter 3.50.1.
- Declarar mínimos reales: Flutter >=3.47.0 / Dart >=3.13.3, exigidos por `material_ui` y dependencias transitivas.
- No usar `system_monitor_kit` para CPU/RAM/red porque simula algunos valores; solo se usa para batería y disco móvil.
- Leer disco de escritorio desde el SO porque `disk_space_plus` solo tiene implementación móvil.
- Inyectar `HardwareService` y `HardwareConfig` en la UI para poder probar sin plugins nativos.
- Condición de compilación con `dart.library.io` para mantener `dart:io` fuera del build web.
- Publicar la primera muestra del stub web en un microtask para no perderla en un `StreamController.broadcast`.
