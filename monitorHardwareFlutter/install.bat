@echo off
cls
echo ================================================
echo Installing Flutter SDK...
echo ================================================
cd "%CD%"

REM Verificar que Flutter está instalado en el sistema
if exist "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\flutter_windows.exe" (
    echo Flutter instalado en PATH: C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter
)

REM Clonar SDK local a directorio de trabajo
if exist "%CD%\C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\flutter_windows.exe" (
    echo Clonando Flutter SDK a este proyecto...
    
    if not exist "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\.dart_tool" (
        mkdir "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\.dart_tool"
    )

    & C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\flutter_windows.exe create \build_runner\bin\cli.exe 2>&1 | Select-Object -First 50 > project_installed.log
) else (
    echo Flutter SDK no encontrado. Usando modo de desarrollo manual...
    echo
    echo Si instalaste Flutter en este directorio, añade al PATH:
    echo %CD%\flutter_tools\bin\cli.exe
    echo
    echo Para usar el SDK local:
    echo Set-Location C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\$C:\Program Files (x86)\flutter 2>&1 || cd ..$C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\$C:\Program Files (x86)
    echo flutter pub get > config_updated.log
)

echo
if exist project_installed.log {
    for /f "delims=" %%i in (project_installed.log) do set line=%%i
    if %line%=="Clonando Flutter SDK a este proyecto..." (
        echo Proceso de clonado completado exitosamente
    ) else (
        echo El script no se ejecutó correctamente. Revisa config_updated.log
        pause
    )
} else {
    echo Sin log, el clonado falló o fue ignorado
    pause
}

echo ================================================
echo Instalación inicializada
echo ================================================
echo
echo Para ejecutar:
echo   flutter pub get  (si usas Flutter SDK)
echo   main.dart  (usando librería compilada)

pause
