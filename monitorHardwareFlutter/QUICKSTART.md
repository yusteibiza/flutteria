> ⚠️ Documento histórico/de diseño del proyecto inicial. Puede contener afirmaciones ya corregidas. El estado real está en README.md y PROGRESO.md.

# 🚀 Quick Start Guide - Hardware Monitor Flutter

## 📦 Instalación Rápida (5 minutos)

### Paso 1: Verificar que tienes Flutter instalado en Windows
```powershell
cd "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter"
flutter --version
```
Debería mostrar una versión de Flutter y Dart.

### Paso 2: Instalar el script de configuración
```powershell
.\setup.bat
```

### Paso 3: Generar dependencias
```powershell
cd "C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter"
flutter pub get
```

### Paso 4: Abrir la app en dispositivo Android/iOS
```powershell
start hardware-monitor\$C:\Program Files (x86)flutter  # Abre el proyecto
# O directamente desde internet:
# http://localhost:4013
```

### Paso 5: Crear nuevo proyecto o migrar archivo de configuración
```powershell
git clone <tu-repo-url>
cd hardware-monitor\$C:\Program Files (x86)flutter
# Clonar config.json existente con copia:
copy config.json hardware-monitor/
```

## 🎯 Primeros Pasos

1. **Abrir la aplicación**: En cualquier plataforma que soporte Flutter web
2. **Seleccionar dispositivo**: Botón "📦 Seleccione un dispositivo" para elegir Android/iOS
3. **Ver métricas**: Monitoriza CPU, RAM, disco, red y batería en tiempo real
4. **Configurar nombre**: Edite `lib/config.dart` si quieres cambiar el nombre

## 🔄 Actualizar la App

```powershell
# Si usas Git:
git pull

# O reiniciar Flutter:
flutter clean
flutter run --release
```

## 💡 Notas Importantes

- **Privacidad**: Los datos seleccionados se muestran solo cuando Android/iOS lo autoriza
- **Actualizaciones**: Reinstalar Flutter SDK puede requerir limpiar la app
- **Soporte**: Si hay problemas con los datos, verifica que Flutter está instalado en PATH correctamente

## 📚 Documentación Completa

Para detalles adicionales:
- **[README.md](README.md)** - Documentación completa
- **[USAGE.md](USAGE.md)** - Guía detallada de uso
- **[DESIGN.md](DESIGN.md)** - Plantillas UI listos para usar

---

**¿Listo para comenzar?** Solo ejecuta `.\setup.bat` y mira a tu dispositivo Android/iOS! 🎉
