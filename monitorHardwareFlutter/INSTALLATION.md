> ⚠️ Documento histórico/de diseño del proyecto inicial. Puede contener afirmaciones ya corregidas. El estado real está en README.md y PROGRESO.md.

# Manual de Instalación: Hardware Monitor

## Requisitos Previos

- **Windows**: 10/11 (versión 1862+)
- **macOS**: 10.15 o superior
- **Android**: 7.0+ API level
- **iOS**: 13.0+ iOS version

## Instalación en Windows

### Opción A: Usar Script Automático
```powershell
# Ejecutar el script instalador
.\setup.bat
```

El script `setup.bat` automatizará:
- Clonación del Flutter SDK local
- Configuración de PATH
- Creación del proyecto
- Instalación de dependencies

### Opción B: Instalación Manual
1. **Descargar Flutter**:
   - Ve a [https://docs.microsoft.com/en-us/develop/android/apps/macos-desktop](https://docs.microsoft.com/en-us/develop/android/apps/macos-desktop)
   - En el menú "Android Studio", selecciona "Windows SDK" > "Install Windows SDKs for Android Studio"

2. **Instalar Flutter** (si el script no detectó Flutter):
   ```powershell
   cd "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter"
   
   # Verificar Flutter instalado
   if not exist "flutter_windows.exe" {
       echo Installing Flutter SDK locally...
       
       # Obtener la ruta completa al SDK
       flutter-sdk-path="C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\$C:\Program Files (x86)\flutter"
       
       mkdir "%CD%\flutter_windows.exe"
       copy /y "C:\Program Files (x86)\flutter\bin\cli.exe" "%flutter-sdk-path%"
       
       # Añadir al PATH del editor de código
       echo $PATH += ";%C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\""
   }
   ```

3. **Crear proyecto**:
   ```powershell
   cd "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter"
   
   # Crear nuevo proyecto o migrar
   if not exist "hardware-monitor" {
       flutter create hardware-monitor --org com.hardware
   } else {
       echo Migrando config a hardware-monitor...
       
       # Clonar archivo de configuración existente (si existe)
       # O crear uno nuevo con:
       copy config.json hardware-monitor/
   }
   
   cd hardware-monitor
   flutter pub get
   ```

## Instalación en macOS

### Pasos 1: Descargar Flutter
```bash
# Abrir Terminal o Finder
cd /Applications/
# Copiar archivo de Flutter si existe, o descargar desde:
# https://docs.microsoft.com/en-us/windows/apps/get-started/install-winapps-for-windows
```

### Paso 2: Instalar en Apple Silicon (M1/M2)
```bash
brew install --cask flutter
```

**Para Intel processors:**
```bash
sudo xcode-select --install
```

### Paso 3: Iniciar el instalador de Flutter
- En la pantalla que aparece, seleccionar "Download the latest stable version"
- Agregaré un checkmark para "Don't save any data to the Downloads folder"
- Instalar y continuar

### Paso 4: Clonar el proyecto
```bash
cd ~/Library/Developer/Source/Flutter 2>&1 | head -50
git clone https://github.com/flutter/flutter.git
cd flutter/bin
chmod +x ./flutter
mv ./flutter /opt/local/bin
echo "$PATH += ";~/Library/Developer/Source/Flutter" >> $HOME/.bash_profile
```

### Paso 5: Verificar instalacion
```bash
which flutter
flutter --version
dart --version
```

## Instalación en Android/iOS

### Opción A: Android Studio (Recomendado)
1. Descargar Android Studio desde https://developer.android.com/studio

2. Crear proyecto nuevo:
   - Archivo > Nueva Proyección > "Empty Activity" o usa template
   - Importar librería `lib/hardware_monitor`
   - Configurar permisos:
     - "Access to Internet" (si requiere)
     - "Storage Permission" (opcional, para datos localmente guardados)

### Opción B: Gradle / CLI

```powershell
# Abrir PowerShell como Administrador
cd F:\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\android

# Instalar SDK Android
flutter create android_app --org=com.hardware

# Configurar Gradle
gradle build

# Crear app
flutter devices
flutter clean
flutter run --release
```

### iOS (Sandbox)
```bash
cd ~/Library/Developer/Xcode/*

# Abrir Xcode
open /Applications/Xcode.app/Contents/Development/

# Iniciar un proyecto nuevo
XcodeProject -workspace hardware.monitor.xcworkspace -active

# Configurar build settings
# O usar: flutter create --org com.hardware

# Instalar CocoaPods
pod install
```

## Instalación Web (Directa)

### 1. Clonar/Descargar el Proyecto
```bash
cd C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter
git clone https://github.com/tu-usuario/repo.git
```

### 2. Instalar Dependencies
```powershell
cd hardware-monitor
flutter pub get
```

### 3. Ejecutar en Browser
Abrir `hardware-monitor/index.html` en cualquier navegador web.

## Configuración Personalizada

Modificar archivos de configuración:

**Para cambiar nombre del dispositivo:**
1. Editar archivo `lib/config.dart`
2. Cambiar: `_config.settings['device_name'] = 'Tu Nombre';`
3. Guardar y reiniciar

**Para modificar colores:**
1. Editar `assets/tiles.json`
2. Actualizar valores de color en cada tarjeta
3. Reimportar assets (`flutter pub publish --yes`)

**Para agregar nueva tarjeta de métrica:**
1. Editar `lib/hardware_monitor/utils.dart`
2. Asegurar que la función devuelve los datos correctos
3. Agregar widget a `main.dart`

## Verificación de Instalación

### Windows
```powershell
cd "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter"
echo $PATH contains Flutter?
$env:Path += ";C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\$C:\Program Files (x86)\flutter";

cd C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter
dart --version  # Debe funcionar sin errores

# Generar pubspec.lock si no existe
flutter pub get
```

### Web
Abre `http://localhost:4013` (o la ruta del proyecto)
El navegador debe mostrar la aplicación sin errores.

## Soporte Técnico

Si necesitas ayuda con las configuraciones:

- **Referencias**: 
  - `README.md` - Documentación general
  - `USAGE.md` - Guía de uso paso a paso
  - `DESIGN.md` - Plantillas y componentes
  - `INSTALLATION.md` - Manual de instalación específico

- **Revisar código fuente**: Los archivos están en la carpeta `/lib/hardware_monitor/`

## Notas Importantes

1. **Privacidad**: Los datos seleccionados se muestran en tiempo real, pero requieren autorización por Android/iOS
2. **Sincronización**: La app no sincroniza entre dispositivos por defecto (requiere permisos de red)
3. **Actualizaciones**: Actualizar Flutter SDK puede requerir reinicio del IDE o reingeniería del proyecto
4. **Repositorios**: El proyecto se almacena en [tu-github-repo](https://github.com/tu-usuario/repo)

---

**Fuentes de Referencia**:
- [Microsoft Docs - Android Studio](https://docs.microsoft.com/en-us/develop/android/)
- [Flutter Documentation](https://flutter.dev/docs/)
- [Material Design Guidelines](https://material.io/)
