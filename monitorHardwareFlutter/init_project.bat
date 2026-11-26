@echo off
cls
echo ========================================
echo Configurando proyecto hardware-monitor
echo ========================================

REM Verificar que el directorio existe
cd "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter"
if not exist .\.dart_tool {
    echo Dirigido a: C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter
} else {
    echo No se detecta un nuevo proyecto. Ya existe una estructura de Flutter en este directorio.
}

echo
echo ========================================
echo Verificando Flutter SDK...
echo ========================================
if (dart -version) {
    echo
    echo Versione de Dart: $(dart -version)
    echo
    echo El proyecto Flutter se ha creado correctamente
    echo
    echo Para generar todos los archivos adicionales del proyecto:
    echo flutter pub get
} else {
    echo
    echo Error: No se encontró el SDK de Dart en este directorio.
    echo
    echo Intenta crear nuevamente el proyecto con:
    echo C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\$flutter create hardware-monitor
}

echo
echo ========================================
echo Proceso de configuración finalizado
echo ========================================

pause
