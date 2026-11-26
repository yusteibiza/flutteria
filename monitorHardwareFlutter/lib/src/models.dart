/// Modelos de datos del monitor de hardware.
library;

/// Estado de batería normalizado, independiente del plugin usado.
enum BatteryLevelState {
  charging,
  discharging,
  full,
  connectedNotCharging,
  unknown,
}

/// Una entrada del registro de actividad mostrado en el panel de la UI.
class ActivityEntry {
  const ActivityEntry({
    required this.time,
    required this.title,
    required this.detail,
  });

  final DateTime time;
  final String title;
  final String detail;

  String get formattedTime =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}:'
      '${time.second.toString().padLeft(2, '0')}';
}

/// Instantánea inmutable de todas las métricas que muestra la aplicación.
class HardwareSnapshot {
  const HardwareSnapshot({
    required this.timestamp,
    this.cpuUsage,
    this.cpuAppUsage,
    this.cpuBrand = 'Desconocido',
    this.cpuPhysicalCores = 0,
    this.cpuLogicalCores = 0,
    this.memoryUsage = 0,
    this.memoryUsedBytes = 0,
    this.memoryTotalBytes = 0,
    this.diskUsage = 0,
    this.diskUsedBytes = 0,
    this.diskTotalBytes = 0,
    this.gpuUsage,
    this.gpuModel,
    this.batteryLevel,
    this.batteryState = BatteryLevelState.unknown,
    this.networkInBytesPerSec,
    this.networkOutBytesPerSec,
    this.realData = false,
    this.errorMessage,
    this.platform = 'desconocida',
  });

  final DateTime timestamp;

  /// Uso global de CPU (0-100), o null si no se puede medir.
  final double? cpuUsage;

  /// Uso del proceso de la app; 100 % equivale a un núcleo ocupado.
  final double? cpuAppUsage;
  final String cpuBrand;
  final int cpuPhysicalCores;
  final int cpuLogicalCores;

  /// Uso de RAM en porcentaje (0-100).
  final double memoryUsage;
  final int memoryUsedBytes;
  final int memoryTotalBytes;

  /// Uso de disco en porcentaje (0-100).
  final double diskUsage;
  final int diskUsedBytes;
  final int diskTotalBytes;

  /// Carga de GPU en porcentaje (0-100), o null si no está disponible.
  final double? gpuUsage;
  final String? gpuModel;

  /// Nivel de batería (0-100), o null en equipos sin batería.
  final double? batteryLevel;
  final BatteryLevelState batteryState;

  /// Tráfico de red en bytes/segundo, o null si la plataforma no lo expone.
  final int? networkInBytesPerSec;
  final int? networkOutBytesPerSec;

  /// True cuando los datos provienen de APIs reales del sistema.
  final bool realData;

  /// Último error no fatal al leer alguna métrica, si lo hubo.
  final String? errorMessage;

  /// Nombre del sistema operativo informado por el servicio.
  final String platform;
}
