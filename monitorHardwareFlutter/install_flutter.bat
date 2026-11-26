@echo off
cls
echo Instalando SDK Flutter...
cd "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter"

REM Instalar flutter_tools (opcional, para crear proyectos)
if not exist "%CD%\flutter_tools\bin\flutter_win_sdk.exe" {
    echo Flutter no instalado, usando modo manual
    Write-Host "Usando Flutter SDK local en C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter"
    cd %CD%

    # Crear estructura básica de proyecto
    if not exist .\.dart_tool {
        mkdir .\.dart_tool
    }

    echo Ejecutando: flutter create hardware-monitor --org com.hardware -p
    flutter create "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\hardware-monitor" --org com.hardware 2>&1 | Out-File -FilePath "project_created.log" -Append

    Write-Host "Proyecto creado" -ForegroundColor Green
} else {
    echo Flutter instalado en el sistema...
    cd %CD%

    if not exist .\.dart_tool {
        mkdir .\.dart_tool
    }
}

pause
