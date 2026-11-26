# Cronómetro

Aplicación Flutter en español para **Android, iOS, Linux, macOS, web y Windows**.

- **Cronómetro:** inicia, pausa, continúa o reinicia la medición. Cada lapso muestra el parcial desde la marca anterior y el total acumulado.
- **Cuenta atrás:** elige 1, 5, 10 o 25 minutos, o configura una duración de hasta 99 h 59 min 59 s. Al terminar aparece un aviso visual; Flutter reproduce la alerta del sistema en los escritorios que la admiten.
- Ambos modos funcionan de forma independiente y miden el tiempo sin depender de la hora del sistema. Si la cuenta atrás termina mientras usas el cronómetro, el aviso queda visible hasta volver a la cuenta atrás. La sesión se pierde si se cierra la app o se recarga la página.

## Ejecución

Desde este directorio, con Flutter instalado:

```sh
flutter pub get
flutter devices
flutter run -d <identificador>
```

Usa `windows`, `linux`, `macos` o `chrome` para esos destinos. Para Android o iOS, elige el identificador del dispositivo o emulador que aparezca en `flutter devices`.

## Compilación

| Destino | Comando | Entorno |
| --- | --- | --- |
| Android | `flutter build apk` | Android SDK |
| iOS | `flutter build ios` | macOS con Xcode y firma configurada |
| Linux | `flutter build linux` | Linux con las herramientas de desarrollo de Flutter |
| macOS | `flutter build macos` | macOS con Xcode |
| Web | `flutter build web` | Flutter; archivos en `build/web/` |
| Windows | `flutter build windows` | Windows con Visual Studio y las herramientas de C++ |

Para revisar el código y ejecutar las pruebas: `flutter analyze` y `flutter test`.
