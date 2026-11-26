import 'package:material_ui/material_ui.dart';

import '../config.dart';

/// Diálogo de configuración: nombre del dispositivo, intervalo y privacidad.
class SettingsDialog extends StatefulWidget {
  const SettingsDialog({super.key, required this.config});

  final HardwareConfig config;

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  late final TextEditingController _nameController;
  late int _seconds;
  late bool _hideValues;
  late bool _highBatteryMode;
  late bool _locked;
  late AppThemeMode _themeMode;
  late AppAccent _accent;
  bool _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.config.deviceName);
    _seconds = widget.config.interval.inSeconds;
    _hideValues = widget.config.hideValues;
    _highBatteryMode = widget.config.highBatteryMode;
    _locked = widget.config.locked;
    _themeMode = widget.config.themeMode;
    _accent = widget.config.accent;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await widget.config.setDeviceName(_nameController.text);
      await widget.config.setInterval(Duration(seconds: _seconds));
      await widget.config.setHideValues(_hideValues);
      await widget.config.setHighBatteryMode(_highBatteryMode);
      await widget.config.setLocked(_locked);
      await widget.config.setThemeMode(_themeMode);
      await widget.config.setAccent(_accent);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = 'No se guardó la configuración. Vuelve a intentarlo.';
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Configuración'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre del dispositivo',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _seconds,
              decoration: const InputDecoration(
                labelText: 'Intervalo de muestreo',
              ),
              items: const [
                DropdownMenuItem(value: 1, child: Text('1 segundo')),
                DropdownMenuItem(value: 2, child: Text('2 segundos')),
                DropdownMenuItem(value: 5, child: Text('5 segundos')),
                DropdownMenuItem(value: 10, child: Text('10 segundos')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _seconds = value);
              },
            ),
            DropdownButtonFormField<AppThemeMode>(
              initialValue: _themeMode,
              decoration: const InputDecoration(labelText: 'Tema'),
              items: const [
                DropdownMenuItem(
                  value: AppThemeMode.system,
                  child: Text('Según el sistema'),
                ),
                DropdownMenuItem(
                  value: AppThemeMode.light,
                  child: Text('Claro'),
                ),
                DropdownMenuItem(
                  value: AppThemeMode.dark,
                  child: Text('Oscuro'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _themeMode = value);
              },
            ),
            DropdownButtonFormField<AppAccent>(
              initialValue: _accent,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Color de énfasis',
                prefixIcon: Icon(Icons.palette_outlined),
              ),
              items: [
                for (final accent in AppAccent.values)
                  DropdownMenuItem(
                    value: accent,
                    child: Row(
                      children: [
                        Icon(Icons.circle, size: 16, color: Color(accent.argb)),
                        const SizedBox(width: 8),
                        Flexible(child: Text(accent.label)),
                      ],
                    ),
                  ),
              ],
              onChanged: _saving
                  ? null
                  : (value) {
                      if (value != null) setState(() => _accent = value);
                    },
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Ocultar valores'),
              subtitle: const Text('Muestra ••• en lugar de las métricas'),
              value: _hideValues,
              onChanged: (value) => setState(() => _hideValues = value),
            ),
            SwitchListTile(
              title: const Text('Ahorro de batería'),
              subtitle: const Text('Reduce la frecuencia de actualización'),
              value: _highBatteryMode,
              onChanged: (value) => setState(() => _highBatteryMode = value),
            ),
            SwitchListTile(
              title: const Text('Bloquear lecturas'),
              subtitle: const Text('Requiere desbloquear para ver los datos'),
              value: _locked,
              onChanged: (value) => setState(() => _locked = value),
            ),
          ],
        ),
      ),
      actions: [
        if (_saveError case final message?)
          Text(
            message,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        TextButton.icon(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
          label: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: const Icon(Icons.save_outlined),
          label: const Text('Guardar'),
        ),
      ],
    );
  }
}

/// Selector de hasta cinco dispositivos, persistido en preferencias.
class DeviceSelectionDialog extends StatefulWidget {
  const DeviceSelectionDialog({
    super.key,
    required this.config,
    required this.onSaved,
  });

  final HardwareConfig config;
  final Future<void> Function() onSaved;

  @override
  State<DeviceSelectionDialog> createState() => _DeviceSelectionDialogState();
}

class _DeviceSelectionDialogState extends State<DeviceSelectionDialog> {
  late List<String> _devices;
  late String _selected;
  final TextEditingController _controller = TextEditingController();
  String? _message;

  @override
  void initState() {
    super.initState();
    _devices = widget.config.devices;
    _selected = widget.config.activeDevice;
    if (!_devices.contains(_selected)) _selected = _devices.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addDevice() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    if (_devices.length >= 5) {
      setState(() => _message = 'Máximo 5 dispositivos.');
      return;
    }
    if (_devices.contains(name)) {
      setState(() => _message = 'Ese dispositivo ya existe.');
      return;
    }
    setState(() {
      _devices.add(name);
      _selected = name;
      _controller.clear();
      _message = null;
    });
  }

  Future<void> _save() async {
    await widget.config.setDevices(_devices);
    await widget.config.setActiveDevice(_selected);
    await widget.config.setDeviceName(_selected);
    await widget.onSaved();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Seleccionar dispositivo'),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioGroup<String>(
              groupValue: _selected,
              onChanged: (value) {
                if (value != null) setState(() => _selected = value);
              },
              child: Column(
                children: [
                  ..._devices.map(
                    (device) => RadioListTile<String>(
                      title: Text(device),
                      value: device,
                      secondary: _devices.length > 1
                          ? IconButton(
                              icon: const Icon(Icons.delete_outline),
                              color: Theme.of(context).colorScheme.error,
                              tooltip: 'Eliminar dispositivo',
                              onPressed: () => setState(() {
                                _devices.remove(device);
                                if (_selected == device) {
                                  _selected = _devices.first;
                                }
                              }),
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Añadir dispositivo (máx. 5)',
                errorText: _message,
              ),
              onSubmitted: (_) => _addDevice(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.add),
                label: const Text('Añadir'),
                onPressed: _addDevice,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
          label: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.check),
          label: const Text('Aplicar'),
        ),
      ],
    );
  }
}
