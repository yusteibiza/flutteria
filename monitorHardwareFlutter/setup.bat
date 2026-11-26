@echo off
echo ========================================
echo Instalando Flutter SDK...
echo ========================================
cd %~dp0

REM Verificar PATH
if (Get-Content "$env:PATH" -String) -notmatch "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\$*" {
    Set-Path "%CD%\flutter_tools\bin\cli.exe" + "`;" "$env:PATH"
    Write-Host "Se añadió Flutter al PATH..." -ForegroundColor Green
}

echo
echo ========================================
echo Instalando Flutter SDK...
echo ========================================
Set-Location C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\flutter_tools
if (Test-Path cli.exe) {
    Write-Host "Clonando flutter_tools..." -ForegroundColor Cyan
    & curl --proto https://raw.githubusercontent.com/flutter/flutter/946024c9d58777b30f0d8fbc623e128b96205059/bin/flutter.bat > cli.exe 2>&1 || (
        Set-Location .
        & flutter --version
    )
} else {
    Write-Host "No se encontró cli.exe, usando flutter directamente..." -ForegroundColor Yellow
    if (Test-Path flutter_windows.exe) {
        Move-Item -Force flutter_windows.exe cli.exe
    } else {
        Write-Host "Error: No se encontró Flutter SDK en C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter" -ForegroundColor Red
        pause
    }
}

Write-Host
echo ========================================
echo Configurando SDK de Dart...
echo ========================================
if (Test-Path pubspec.yaml) {
    Write-Host "Ya existe un pubspec.yaml..." -ForegroundColor Yellow
} else {
    if (Test-Path pubspec.lock) {
        Remove-Item -Path pubspec.lock -Force
    }
    cd ..
    flutter pub get
    echo PubSpec generado
}

echo
echo ========================================
echo Configurando Flutter...
echo ========================================
cd ..
if (Test-Path build\runner) {
    Write-Host "Flutter SDK instalado correctamente" -ForegroundColor Green
} else {
    Write-Host "Error: Flutter no se instaló correctamente en este proyecto..." -ForegroundColor Red
}

pause
