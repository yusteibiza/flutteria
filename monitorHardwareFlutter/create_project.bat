@echo off
echo Creando proyecto Flutter...

REM Verificar si el directorio existe
if not exist "F:\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter" mkdir "F:\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter"

REM Clonar proyecto base o crear estructura
cd /d F:\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter

REM Verificar Flutter instalada
if (dart -version & findstr /A "Dart SDK version: '") set %FLUTTER_ROOT%=%CD%\flutter_tools\bin\cli.bat
echo Flutter no está instalado, usando modo desarrollo manual
echo
echo Proyecto creado. Instale pub.dev para Flutter: flutter pub get

pause
