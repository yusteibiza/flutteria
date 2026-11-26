> ⚠️ Documento histórico/de diseño del proyecto inicial. Puede contener afirmaciones ya corregidas. El estado real está en README.md y PROGRESO.md.

# Guía de Uso: Hardware Monitor

## Instalación Básica (Windows)

### Método 1: Usar Script Automático
```powershell
.\setup.bat
```
El script instalará Flutter SDK y creará el proyecto automáticamente.

### Método 2: Instalar Flutter Manualmente

1. **Descargar Flutter**:
   - Ve a https://flutter.dev/docs/get-started/install/windows
   - Descarga "Flutter" (Windows) instalable en un solo clic

2. **Instalar Flutter**
   ```powershell
   # Abre PowerShell como administrador
   flutter doctor --install
   ```

3. **Configurar PATH**
   Si el script no detecta Flutter:
   - Abre el editor de código (VS Code o similar)
   - Navega a `C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\`
   - Añade al final del Path:
     ```
     C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\flutter_tools\bin\cli.exe
     ```

## Configuración del Proyecto

### 1. Clonar el Código
```powershell
git clone <tu-url-de-repo>
```

### 2. Instalar Dependencias
```powershell
flutter pub get
```

### 3. Verificar Instalación
```powershell
dart --version
flutter doctor
```

## Primeras Ejecuciones

### En Browser (Web)
Abre `C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter` en un navegador web y ejecuta:

```powershell
.\setup.bat
# Luego abre en navegador:
start C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\index.html
```

### Android Studio / Aarthenic
1. Instala Android Studio
2. Ve a Settings > Projects > Add New Project
3. Selecciona "Empty Activity" o usa un template
4. Importa la carpeta `lib/hardware_monitor` como librería

### Ejecutable Local (Windows)
```powershell
.\setup.bat
flutter run --release  # Si tienes Flutter instalado
# O mejor:
echo $PATH += ";C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\$C:\Program Files (x86)\flutter"
```

## Uso de la Aplicación

### Panel Principal
El sistema te muestra en tiempo real:
- **CPU**: % uso actual del procesador
- **RAM**: % uso de memoria disponible
- **DISC**: % espacio en disco
- **NET**: % tráfico de red
- **GPU**: % uso de tarjeta gráfica
- **Batería**: Nivel y estado

### Botón "Seleccionar Dispositivo"
1. Aparecerá una lista de dispositivos permitidos (Android/iOS)
2. Selecciona el dispositivo que deseas monitorear
3. Solo se mostrará información de ese dispositivo activo

### Configuración
- **Nombre del dispositivo**: Personaliza el título
- **Método de monitoreo**: CPU & Memory / CPU / Memory solo
- **Alto consumo de batería**: Activa si el dispositivo está en modo alto
- **Bloqueado**: Bloquea acceso temporal hasta que se reinicie

### Botones Flotantes
- **Volver**: Vuelve al panel principal (usa botones para volver)
- **Ver más detalles**: Muestra información completa en lista

## Configuración Multidispositivo

### Monitorear varios dispositivos simultáneamente
1. En el panel principal, verás "X dispositivos" seleccionados
2. Usa el botón "Seleccionar Dispositivo" para añadir más
3. Puedes seleccionar hasta 5 dispositivos a la vez

### Privacidad en tiempo real
- Los datos no se muestran hasta que activas los permisos de Android/iOS
- No se muestra información sensible hasta confirmar consentimiento
- Se pueden bloquear accesos temporales

## Optimización del Rendimiento

### Para Android / iOS
El app usa métodos nativos para obtener:
- CPU utilization (a través de `/proc/cpuinfo` o `getcpu`)
- Memory usage (RAM)
- Storage capacity (HDD/SSD)
- Network stats (in/out bytes per second)
- Battery level

### Para Windows
El sistema usa WMI (Windows Management Instrumentation) para:
- Obtener CPU information a través de Get-WmiObject
- Leer información del disco y RAM
- Capturar estadísticas de red en tiempo real

## Troubleshooting

### Problema: No hay datos mostrando
**Solución**:
1. Verifica que Flutter esté instalado correctamente
2. Ejecuta `flutter doctor`
3. Asegúrate de tener conexión a internet

### Problema: App no se inicia
**Solución**:
1. Revisa el PATH en Windows
2. Intenta ejecutar desde C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter
3. Actualiza Flutter SDK si es necesario

### Problema: Datos de red incorrectos
**Solución**:
- Las métricas de red pueden variar según la configuración del sistema
- Para valores más precisos, usa un monitor de tráfico de red como "Network Monitor"

## Exportación de Datos

### Descargar Información Completa
```powershell
# En Android Studio - Settings > About > App Info > Device
# O en Windows: Run desde el directorio padre

# Esto te dará información detallada de cada dispositivo
```

## Mejoras Futuras (Propuestas)

- [ ] Añadir gráfico de barras para CPU vs memoria
- [ ] Monitoreo de temperatura y voltaje
- [ ] Predicción de consumo energético
- [ ] Soporte para servidores de red locales
- [ ] Gráfico histórico de actividad

---

**Nota**: Si encuentras problemas con la instalación, revisa que el SDK Flutter esté instalado en una carpella compartida accessible. El script instalará en `C:\Users\Yuste\Programacion\Flutter\IA\monitorHardwareFlutter\` por defecto.

## Ayuda

Para más información:
- [Documento de Diseño](./DESIGN.md)
- [Plantilla UI](./ui_templates/)
- [Configuración JSON](./config.json)
