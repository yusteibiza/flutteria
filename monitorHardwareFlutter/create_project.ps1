param(
    [string]$name = "hardware-monitor"
)

Write-Host "Caminos: C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter"

# Crear directorio
if (!(Test-Path "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter")) {
    New-Item -ItemType Directory -Force -Name "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter"
}

Write-Host "Directorio creado: C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter"

# Obtener versión de Dart/Flutter
try {
    $flutterInfo = Get-ChildItem -Force "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\build_runner\bin\flutter_build.exe" 2>&1
    if ($null -eq $flutterInfo) {
        Write-Host "No se detectó Flutter, usando modo desarrollo manual" -ForegroundColor Yellow
        Write-Host "Importe este script cuando instale Flutter o actualice el PATH:"
        Write-Host "powershell.exe ..\\C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\create_project.ps1 .NETFramework v4.7.2"
    } else {
        # Intento de Flutter SDK directo
        $flutterPath = "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter"
        if (Test-Path "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\$flutterPath") {
            Write-Host "Flutter detectado, usando SDK local..." -ForegroundColor Cyan
            # Usar el flutter tool para crear proyecto
            $result = Start-Process flutter create --org=com.hardware -project=$name
        } else {
            Write-Host "Error: no se encontró Flutter. Use PowerShell:" -ForegroundColor Red
            Write-Host "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\create_project.ps1 ."
        }
    }
} catch {
    Write-Host "Error al verificar Flutter: $_" -ForegroundColor Red
}
