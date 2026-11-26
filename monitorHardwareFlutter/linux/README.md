# Hardware Monitor Flutter en Linux

La aplicación usa el runner GTK de [`linux/`](./), el punto de entrada
[`lib/main.dart`](../lib/main.dart) y el ejecutable `hardware_monitor`.
Los comandos de Flutter se ejecutan desde la raíz del proyecto.

## Preparar Debian o Ubuntu

Instala las herramientas de compilación y las cabeceras de GTK:

```bash
sudo apt update
sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev \
  liblzma-dev libstdc++-12-dev libdrm-amdgpu1
```

Instala o selecciona un [Flutter SDK para Linux](https://docs.flutter.dev/platform-integration/linux/setup) compatible
con `pubspec.yaml` (Flutter 3.47.0 o posterior). Comprueba que el `flutter`
de tu `PATH` pertenece al SDK de Linux; en WSL, evita reutilizar el SDK de Windows.

```bash
flutter --version
flutter config --enable-linux-desktop
flutter doctor -v
flutter pub get
flutter devices
```

El binario precompilado de `easy_monitoring` 0.1.2 es para x86-64 y requiere
glibc 2.34 o posterior. El plugin puede descargar otro precompilado x86-64 al
configurar CMake; no valida su arquitectura. Si no consigue un binario,
su compilación desde fuentes requiere Rust con soporte de la edición 2024
y `libdrm-dev`. Esta configuración se verificó en x86-64, no en ARM64.

## Ejecutar y depurar

```bash
flutter run -d linux
```

En VS Code, abre el proyecto desde Linux y selecciona **Hardware Monitor ·
Linux (debug)** en **Ejecutar y depurar**. Pulsa **F5**; guardar un `.dart`
modificado ejecutará Hot Reload. En WSL 2 abre el proyecto con **Remote - WSL**
y usa WSLg para mostrar la ventana. En la vista de extensiones, instala
Flutter en el entorno remoto con **Install in WSL: Debian**. Es preferible trabajar en una copia dentro
de `~/` para que Windows y Linux no compartan la caché de Flutter ni los
enlaces generados de plugins. Si la extensión detecta el SDK de Windows,
configura `dart.flutterSdkPath` en los ajustes remotos de VS Code con la
carpeta del SDK de Linux, sin el subdirectorio `bin`.

En Linux se leen los recursos del entorno donde se ejecuta la aplicación.
En WSL, CPU, disco y red describen el entorno Linux y sus recursos visibles,
no el equipo Windows completo. La GPU puede figurar como `N/D`. En Linux
la app consulta nivel y estado de batería a través de UPower, sin consultar
el modo de ahorro. Si UPower no está disponible o no publica una batería,
se muestra `N/D`.

## Alternar entre Windows y WSL

Usa una copia del proyecto en cada sistema de archivos: la de Windows en
su unidad y la de Debian en `~/`. Comparte el código fuente y `pubspec.lock`,
pero deja que cada copia genere su propio `build/`, `.dart_tool/`,
`.flutter-plugins-dependencies` y `linux/flutter/ephemeral/`.

Si abriste la misma carpeta desde WSL y Windows muestra errores de imports,
detén la sesión de WSL y ejecuta `flutter pub get` **en PowerShell**, usando
el Flutter de Windows. Si VS Code conserva los avisos, ejecuta
**Dart: Restart Analysis Server** en la paleta de comandos.

## Si WSLg pierde la conexión

Los avisos de paquetes con versiones más recientes y del tema del cursor no
impiden que Flutter arranque. Si la ventana se cierra sola con
`D3D12: Removing Device`, prueba desde Debian con renderizado por software de
Mesa para aislar el controlador gráfico de WSLg:

```bash
GDK_BACKEND=x11 LIBGL_ALWAYS_SOFTWARE=1 flutter run -d linux
```

Este ajuste solo afecta a ese proceso y puede reducir el rendimiento.

## Compilar y distribuir

```bash
flutter build linux --release
./build/linux/x64/release/bundle/hardware_monitor
```

La ruta anterior corresponde a x86-64. Para mover el programa copia la
carpeta `bundle/` completa, incluidos `lib/` y `data/`. El equipo destino
debe tener GTK 3, `libdrm-amdgpu1` (en Debian/Ubuntu) y bibliotecas del sistema
compatibles con las que se usaron al compilar. Puedes comprobar dependencias con:

```bash
ldd build/linux/x64/release/bundle/hardware_monitor
ldd build/linux/x64/release/bundle/lib/libeasy_monitoring.so
```
