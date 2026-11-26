# Hardware Monitor (Flutter)

Estado real del proyecto: **reparado y verificado el 24/11/2026**. Ya no contiene constantes falsas ni APIs inventadas.

## Qué hace

Aplicación Flutter que muestra en tiempo real métricas del equipo donde se ejecuta:

- CPU, RAM y GPU con datos nativos reales cuando el plugin `easy_monitoring` está disponible.
- Disco y batería con `system_monitor_kit` (que usa plugins de plataforma reales).
- Tráfico de red calculado a partir de contadores del sistema operativo.
- Panel de actividad con lecturas recientes y avisos locales (CPU alta, memoria alta, disco casi lleno, batería baja).
- Preferencias persistentes con `shared_preferences`, incluido tema claro, oscuro o del sistema.
- Nombre de la aplicación: **Hardware Monitor Flutter** en Android, iOS, web, macOS, Linux y Windows.
- Interfaz responsive (1, 2, 3 o 4 columnas según el ancho disponible).

## Estado de cada métrica

| Métrica | Origen real | Disponibilidad |
|---------|-------------|----------------|
| CPU | `easy_monitoring` (sysinfo) en escritorio e iOS. En Android, `/proc/stat` si es accesible; en caso contrario, `Process.getElapsedCpuTime()` mide solo Hardware Monitor y se muestra como `App:`. | Nativo; la carga global depende de los permisos del dispositivo. Web: no disponible. |
| RAM | `easy_monitoring` (sysinfo) | Nativo. Web: no disponible. |
| GPU | `easy_monitoring` (gfxinfo) | Solo si `available == true`; si no, `N/D`. |
| Disco | `disk_space_plus` en móvil; comandos del SO en escritorio | Nativo. Web: no disponible. |
| Batería | `battery_plus` directo en Linux (UPower); `system_monitor_kit` en los demás destinos nativos. | Equipos con batería cuando el sistema expone nivel y estado; si no, `N/D`. |
| Red | Contadores del SO | Windows (`Get-NetAdapterStatistics`), Android (`TrafficStats`), Linux (`/proc/net/dev`), macOS (`netstat -ib`). Web e iOS: no disponible. |
| Actividad | Lecturas recientes reales (máximo una cada 10 s) y cálculo local de umbrales | Con datos de CPU/RAM y/o red. Las alertas tienen prioridad sobre las lecturas periódicas. |

**Importante:** la app nunca inventa porcentajes. Si una API falla o no hay datos nativos, se muestra `N/D` (y un aviso cuando procede) en lugar de un `0.0 %` falso.

## Arquitectura

```
lib/
├── main.dart                     Punto de entrada; inyecta servicio y configuración
└── src/
    ├── models.dart                HardwareSnapshot, ActivityEntry, BatteryLevelState
    ├── hardware_service.dart      Contrato HardwareService + fábrica por plataforma
    ├── hardware_service_io.dart   Implementación nativa
    ├── cpu_identity.dart          Fallback real de marca/SoC en Android
    ├── cpu_info_channel.dart      Canal nativo para leer propiedades del SoC
    ├── android_system_channel.dart Canal nativo de hilos y red en Android
    ├── hardware_service_stub.dart Implementación web honesta (sin datos falsos)
    ├── disk_reader_io.dart        Espacio de disco en escritorio desde el SO
    ├── network_reader.dart        Import condicional de lectura de red
    ├── network_reader_io.dart     Contadores de red por SO
    ├── network_reader_stub.dart   Sin contadores en web
    ├── config.dart                SharedPreferences reales
    └── ui/
        ├── dashboard.dart         Pantalla principal, actividad y system info
        ├── metric_card.dart       Tarjeta reutilizable de métrica
        └── dialogs.dart           Ajustes y selector de dispositivos
android/app/src/main/kotlin/.../MainActivity.kt  Canales nativos de CPU y red
```

Los archivos antiguos `lib/hardware_monitor/*.dart` y `example/main_example.dart` se conservan como `export` de compatibilidad.

## Ejecutar

Verificado con Flutter 3.50.1 / Dart 3.14.0. Mínimos declarados: Flutter 3.47.0 / Dart 3.13.3.

```powershell
flutter pub get

# Windows
flutter run -d windows

# Web (métricas no disponibles, UI y preferencias sí)
flutter run -d chrome

# Linux (desde Linux o WSL 2 con WSLg)
flutter run -d linux

# Android
flutter run -d android
```

Para instalar las dependencias, depurar con VS Code o generar el ejecutable,
consulta [la configuración de Linux](linux/README.md).

## Configuración disponible

- Nombre del dispositivo activo.
- Lista local de hasta 5 dispositivos (etiquetas guardadas en este equipo; **no** monitoriza equipos remotos).
- Intervalo de muestreo: 1, 2, 5 o 10 segundos.
- Ocultar valores (`•••`).
- Modo ahorro de batería (fuerza mínimo 5 s).
- Bloquear/desbloquear lecturas en la UI.
- Tema: según el sistema, claro u oscuro. Se carga antes del primer frame para evitar un cambio visual al arrancar.

**No implementado:** cifrado de datos, sincronización entre dispositivos, autorización biométrica, monitorización remota y métricas nativas en la web.

## Verificación

Comandos ejecutados con resultado correcto:

```powershell
flutter analyze                  # No issues found
flutter test                     # 12/12 pruebas superadas
flutter build web --release
flutter build windows --release
flutter build apk --debug
```

Notas:

- Linux x64 se compiló y arrancó en Debian 12 con WSLg. macOS e iOS no se compilaron en este entorno.
- El build de Android muestra un aviso de Flutter sobre plugins que todavía aplican el Kotlin Gradle Plugin (`device_info_plus`, `system_monitor_kit`). Se añadió `kotlin.incremental=false` en `android/gradle.properties` para evitar fallos de cachés Kotlin en Windows.
- El primer intervalo de red puede mostrar `0` porque se necesitan dos lecturas para calcular una tasa. En Android 10+ se usa `TrafficStats` porque `/proc/net/dev` está bloqueado para apps normales.
- En el POCO F7, `easy_monitoring` puede devolver `Unknown CPU` y su kernel GKI 2.0 no expone el SoC en `/proc/cpuinfo`. La app lee la propiedad real `ro.soc.model` mediante un canal nativo; con `QTI SM8735` muestra `Qualcomm Snapdragon 8s Gen 4 (SM8735)`, verificado en el dispositivo físico. Los codenames (`sun`, `crow`, …) son ambiguos y **no** se traducen a un SoC concreto. Si no hay ningún identificador fiable, se mantiene `Desconocido`.
- GPU no disponible, batería sin sensor y web muestran `N/D`; si falla el stream nativo se descarta la última muestra en vez de presentarla como actual.
- Ocultar valores/bloquear también enmascara modelo de GPU, información del sistema y detalle de la actividad.

## Archivos históricos

`public/`, `assets/tiles.json`, `assets/splashscreen.css`, `config.json`, `CUSTOM_CONFIG.json`, los scripts `.bat`/`.ps1`, `.gitmodules` y los archivos `*_SUMMARY.md`, `DESIGN.md`, `USAGE.md`, `INSTALLATION.md`, `PROJECT_README.md` y `QUICKSTART.md` son plantillas/originales del proyecto inicial. **No son consumidos por la app Flutter.** La web real se genera desde `web/index.html`. El build release de Android usa la firma debug del template: configura tu propio signing antes de distribuir.

El estado de avance se mantiene en `PROGRESO.md`.
