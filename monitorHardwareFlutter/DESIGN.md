> ⚠️ Documento histórico/de diseño del proyecto inicial. Puede contener afirmaciones ya corregidas. El estado real está en README.md y PROGRESO.md.

# Plantillas y Diseños del Proyecto

Este documento describe las plantillas de UI que están disponibles para el monitor de hardware.

## Estructura del Diseño

### Color Palette
- **Primary**: Purple (#6200ea) - Para botones, bordes, elementos destacados
- **Secondary**: Blue/Purple grays - Para fondos, tarjetas secundarias
- **Success**: Green (#00c853) - Para éxito
- **Error**: Red (#dc3545) - Para errores
- **Warning**: Orange (#ff9800) - Para advertencias

### UI Components by Widget Category

## CPU Monitor Widgets

### 1. CPU Gauge Chart (Circular Progress)
```dart
Container(
  width: 200,
  height: 160,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(50),
    color: Colors.purple[900],
    border: Border.all(color: Colors.purple withAlpha(30)),
  ),
  child: SizedBox(
    height: 22,
    width: double.infinity,
    child: CircularPercentIndicator(value: _getCpuPercentage(), color: Colors.white),
  ),
)
```

### 2. CPU Info Cards
```dart
TextButton.icon(
  onPressed: () => showMoreCpuDetails(context),
  icon: Icon(Icons.info_outline, color: Colors.purple[700]),
  label: const Text('Ver detalles del núcleo'),
)
```

## RAM Monitor Widgets

### 1. Memory Status Gauge
```dart
Text(
  _formatValue(_getMemoryUsage()),
  style: TextStyle(
    fontSize: 48,
    fontWeight: FontWeight.bold,
    color: Colors.purple[700],
  ),
)
```

### 2. Memory Bar with Detail
```dart
Column(
  children: [
    Text('RAM Asegurada', style: TextStyle(color: Colors.white70)),
    SizedBox(height: 4),
    LinearProgressIndicator(value: _getMemoryPercentage(), color: Colors.purple[700]),
    SizedBox(height: 8),
    Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          Icon(Icons.memory, color: Colors.purple[700], size: 20),
          Expanded(child: Text('58.7 GB / 96 GB')),
        ],
      ),
    ),
  ],
)
```

## DISC Monitor Widgets

### 1. Disk Usage Bar
```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.purple[700],
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          Text('DISC', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('15.2 GB / 78.3 GB', style: TextStyle(color: Colors.white60, fontSize: 12)),
        ],
      ),
    ),
    Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Text(
        'Almacenamiento Total',
        style: TextStyle(color: Colors.grey[500], fontSize: 12),
      ),
    ),
    SizedBox(height: 4),
    LinearProgressIndicator(value: _getStoragePercentage(), color: Colors.purple[700]),
  ],
)
```

## NET Monitor Widgets

### 1. Network Speed Gauge
```dart
Row(
  children: [
    Text('NET', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    SizedBox(width: 8),
    Padding(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ENTRADAS', style: TextStyle(color: Colors.purple[700], fontWeight: FontWeight.bold)),
          Text('4.3 MB/s', style: TextStyle(color: Colors.white60, fontSize: 12)),
          SizedBox(height: 8),
          Text('SAIDAS', style: TextStyle(color: Colors.purple[700], fontWeight: FontWeight.bold)),
          Text('3.1 MB/s', style: TextStyle(color: Colors.white60, fontSize: 12)),
        ],
      ),
    ),
  ],
)
```

## GPU Monitor Widgets

### 1. GPU Bar with Performance Indicator
```dart
Text(
  'GPU - Rendering',
  style: TextStyle(color: Colors.purple[700], fontSize: 14, fontWeight: FontWeight.w600),
),
LinearProgressIndicator(value: _getGPUPercentage(), color: Colors.purple[700]),
SizedBox(height: 8),
Text('Rendering Time: 23ms', style: TextStyle(color: Colors.grey[400], fontSize: 11)),
```

## Sistema Widgets

### 1. System Status Card
```dart
Row(
  children: [
    Container(
      padding: EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.3),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(Icons.check_circle, color: Colors.white, size: 16),
    ),
    SizedBox(width: 12),
    Text('System Online', style: TextStyle(color: Colors.grey[700], fontSize: 13, fontWeight: FontWeight.w500)),
    SizedBox(width: 8),
    Text('Version: 5.12.3', style: TextStyle(color: Colors.purple[700], fontSize: 12, fontWeight: FontWeight.bold)),
  ],
)
```

## Animaciones y Transiciones

### Smooth Scale in
```dart
Animation(
  Tween(begin: Offset.zero, end: Offset(0.5, 0.5)),
  duration: Duration(milliseconds: 300),
  curve: Curves.easeInOut,
  child: Container(
    decoration: BoxDecoration(color: Colors.purple[800], borderRadius: BorderRadius.circular(12)),
    margin: EdgeInsets.only(bottom: 16),
  ),
)
```

### Pop-in Effect for New Devices
```dart
Container(
  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 40),
  padding: const EdgeInsets.all(15),
  decoration: BoxDecoration(
    color: Colors.purple.withOpacity(0.2),
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: Colors.purple withAlpha(30)),
  ),
  child: FadeIn(
    animation: TweenAnimationBuilder(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeOut,
      begin: Offset.zero,
      end: Offset(1.0, 0),
      builder: (context, value, child) => Transform.translate(
        offset: Offset(value.dx / value.duration, value.dy / value.duration),
        child: FadeInPageView.builder(
          itemCount: 3,
          itemBuilder: (context, index) {
            return FadeInKey.frame(child: PageView.indexed(
              children: [widget1, widget2, widget3],
              onGeneratedIndexChange: (_) {},
            ));
          },
        ),
      ),
    ),
  ),
)
```

## Responsive Breakpoints

### Mobile (Smallest)
```dart
// Container height max: 400px
// Grid columns: 1-2
// Text size: 14-16px
```

### Tablet (Medium)
```dart
// Container height max: 600px
// Grid columns: 2-3
// Text size: 16-18px
// Padding: 16px
```

### Desktop (Largest)
```dart
// Container width: auto (max 1200px)
// Grid columns: 4
// Text size: 18-24px
// Layout: Flexbox/Grid
```

## Colores por Estado

### CPU Color Mapping
| % Usage | Color Value | Hex |
|---------|-------------|-----|
| > 90%   | #dc3545      | Red |
| 80-90%  | #ff9800     | Orange |
| 60-80%  | #ffc107     | Yellow |
| < 60%   | #28a745     | Green |

### Battery Color Mapping
| % Level | Status Text | Background |
|---------|-------------|------------|
| > 90%   | "Chargado"  | Green      |
| 60-90%  | "Batería"    | Purple     |
| < 60%   | "Cargando"  | Orange     |

## Iconos Disponibles (Material Icons)

| Icon | Descripción | Uso |
|------|-------------|-----|
| `Icons.cpu` | CPU | Procesador |
| `Icons.memory` | RAM | Memoria |
| `Icons.disk_full` | Storage Disco | Almacenamiento |
| `Icons.network` | Network | Red |
| `Icons.graphics` | GPU | Gráfica |
| `Icons.battery_charging_full` | Battery Charged | Batería (alto) |
| `Icons.battery_charging_port` | Battery Charging | Batería (cargando) |

## Utilidades de Datos

### Formato de Datos
```dart
// Float to String con padding
Text('64.72 MB/s', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500))

// Format percentage with suffix
Text(
  '${_formatValue(percentage)}%',
  style: TextStyle(
    color: Colors.white,
    fontSize: 28,
    fontWeight: FontWeight.bold,
  ),
) + Text('GB/s')
```

### Padding Customizado para Componentes
```dart
Container(
  padding: EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 10,
  ),
  borderRadius: BorderRadius.circular(8),
)
```

## Animaciones de Transición

### Fade Transition (Fondo)
```dart
@override
 Widget build(BuildContext context) {
   return AnimatedBuilder(
     animation: widget.animation,
     builder: (context, child) {
       return Container(
         margin: const EdgeInsets.only(bottom: 16),
         decoration: BoxDecoration(
           gradient: LinearGradient(
             begin: widget.animation.begin!,
             end: widget.animation.end!,
             colors: [
               widget.colors[0],
               widget.colors[1],
             ],
           ),
         ),
         child: FadeIn(
           duration: Duration(milliseconds: 300),
           curve: Curves.easeOut,
           child: child,
         ),
       );
     },
   );
 }
```

### Slide Transition (Widget)
```dart
@override
 Widget build(BuildContext context) {
   return AnimatedSlide(
     alignment: Alignment.topRight,
     duration: Duration(milliseconds: 300),
     curve: Curves.easeInOut,
     child: FadeIn(
       animation: widget.animation,
       duration: Duration(milliseconds: 400),
       child: child,
     ),
   );
 }
```

## Estado de Widget (Visibility)

### Opacity Control
```dart
Container(
  decoration: BoxDecoration(color: Colors.purple[800], borderRadius: BorderRadius.circular(12)),
  child: FadeIn(
    animation: widget.animation,
    duration: Duration(milliseconds: 300),
    curve: Curves.easeOut,
    builder: (context, value) => Stack(
      children: [
        if (!value.inAnimation) 
          SizedBox.shrink(), // Selecciona "Selecciona un dispositivo"
        
        child: Container(
          decoration: BoxDecoration(color: Colors.purple[800], borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.all(16),
          child: Icon(Icons.home, color: Colors.white, size: 48),
        ),
      ],
    ),
  ),
)
```

## Error Handling y Feedback

### Shake Animation (Error en el dispositivo)
```dart
@override
 Widget build(BuildContext context) {
   return AnimatedBuilder(
     animation: widget.animation,
     builder: (context, child) {
       return Container(
         decoration: BoxDecoration(color: Colors.grey[900], borderRadius: BorderRadius.circular(12)),
         padding: const EdgeInsets.all(8),
         child: Row(
           children: [
             SizedBox(width: 4),
             Expanded(child: CircularProgressIndicator(strokeWidth: 3, valueColor: AlwaysStoppedAnimation<Color>(Colors.red))),
           ],
         ),
       );
     },
   );
 }
```

## Configuración de Datos

### Persistencia de Datos (SharedPreferences)
```dart
// En main.dart
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _saveDeviceSelection() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('selected_device', deviceName);
  
  // O guarda en config.dart como configuramos en el código fuente
}
```

---

## Recursos Adicionales

### Templates de Componente
Crear componentes reutilizables:
```dart
/// Widget de CPU Monitor Reutilizable
class CPUGauge extends StatelessWidget {
  final double usage;
  
  const CPUGauge({super.key, this.usage = 0.5});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: _getColorForUsage(usage),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${_formatValue(usage)}%', style: TextStyle(color: Colors.white70, fontSize: 14)),
          LinearProgressIndicator(value: usage, color: Colors.purple),
          Text(_getCpuType(), style: TextStyle(fontSize: 11, color: Colors.grey[600])),
        ],
      ),
    );
  }
}

// Widget de Memoria Monitor Reutilizable
class RAMEngineering extends StatelessWidget {
  final double percentage;
  
  const RAMEngineering({super.key, this.percentage = 0});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.purple[800], borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Expanded(child: Text('RAM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.purple[800],
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              width: 60,
              height: 20,
              child: Padding(
                padding: EdgeInsets.only(top: 2),
                child: SizedBox(
                  height: 20,
                  child: LinearProgressIndicator(value: percentage / 100, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

### Helper Functions para Datos
```dart
/// Convertir porcentaje a tamaño en píxeles (proporcional)
Widget _scaleToPx(double percent, double baseSize, double? maxPercent) {
  return AnimatedContainer(
    width: percent / maxPercent!, *baseSize,
    height: 16,
    decoration: BoxDecoration(color: Colors.purple[700], borderRadius: BorderRadius.circular(4)),
  );
}

/// Formatear bytes a texto (KB, MB, GB)
String _formatBytes(double bytes) {
  if (bytes < 1024) return '${_floatToString(bytes)} B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024) return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}
```

## Próximas Mejoras de Diseño

### Futuras Funcionalidades:
- Gráficos personalizados con librerías como Chart.js
- Animaciones más dinámicas y fluidas
- Modo oscuro personalizado (toggle en configuración)
- Iconografía personalizada para cada dispositivo
- Sound effects para eventos importantes (boot, actualización de datos)
- Persistencia de preferencias del usuario

---

**Nota**: Estas plantillas pueden ser usadas como base o extendidas según los requerimientos específicos del proyecto. Cada widget está diseñado para ser escalable y reutilizable.
