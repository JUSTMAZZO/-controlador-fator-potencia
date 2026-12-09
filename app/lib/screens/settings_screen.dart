import 'package:flutter/material.dart';

import '../state/controller_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.state});

  final ControllerState state;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _hostCtrl;
  late final TextEditingController _portCtrl;
  late final TextEditingController _vCalCtrl;
  late final TextEditingController _iCalCtrl;
  late final TextEditingController _faseCalCtrl;
  late bool _simMode;
  bool _calInitialized = false;

  @override
  void initState() {
    super.initState();
    _hostCtrl = TextEditingController(text: widget.state.host);
    _portCtrl = TextEditingController(text: widget.state.port.toString());
    _vCalCtrl = TextEditingController(text: '234.26');
    _iCalCtrl = TextEditingController(text: '15.15');
    _faseCalCtrl = TextEditingController(text: '1.70');
    _simMode = widget.state.simulationMode;
  }

  @override
  void dispose() {
    _hostCtrl.dispose();
    _portCtrl.dispose();
    _vCalCtrl.dispose();
    _iCalCtrl.dispose();
    _faseCalCtrl.dispose();
    super.dispose();
  }

  void _syncCalibrationFields() {
    final t = widget.state.latest;
    if (t == null || _calInitialized) return;
    _vCalCtrl.text = t.vCal.toStringAsFixed(2);
    _iCalCtrl.text = t.iCal.toStringAsFixed(2);
    _faseCalCtrl.text = t.phaseCal.toStringAsFixed(2);
    _calInitialized = true;
  }

  Future<void> _saveConnection() async {
    final port = int.tryParse(_portCtrl.text.trim()) ?? 80;
    await widget.state.updateConnection(
      host: _hostCtrl.text,
      port: port,
      simulationMode: _simMode,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Configuração de conexão atualizada.')),
    );
  }

  Future<void> _sendCalibration() async {
    final v = double.tryParse(_vCalCtrl.text.replaceAll(',', '.'));
    final i = double.tryParse(_iCalCtrl.text.replaceAll(',', '.'));
    final f = double.tryParse(_faseCalCtrl.text.replaceAll(',', '.'));
    if (v == null || i == null || f == null || v <= 0 || i <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Valores inválidos. V_CAL e I_CAL devem ser > 0.')),
      );
      return;
    }

    await widget.state.sendCalibration(vCal: v, iCal: i, phaseCal: f);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Calibração enviada para o Arduino (salva na EEPROM).')),
    );
  }

  @override
  Widget build(BuildContext context) {
    _syncCalibrationFields();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Conexão Wi-Fi (ESP32 Ponte)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _hostCtrl,
                  decoration: const InputDecoration(
                    labelText: 'IP do ESP32 (padrão SoftAP: 192.168.4.1)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _portCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Porta HTTP (padrão: 80)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Modo Simulação (sem ESP32)'),
                  subtitle: const Text('Gera carga indutiva virtual para testar o app.'),
                  value: _simMode,
                  onChanged: (v) => setState(() => _simMode = v),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _saveConnection,
                        child: const Text('Salvar conexão'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: _simMode ? null : widget.state.bindWifi,
                      child: const Text('Vincular Wi-Fi'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Calibração Remota (EmonLib)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Ajuste fino comparando com multímetro e alicate amperímetro (docs/CALIBRACAO.md).',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _vCalCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'V_CAL (ZMPT101B)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _iCalCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'I_CAL (ACS712)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _faseCalCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'FASE_CAL (defasagem)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: widget.state.busyCommand ? null : _sendCalibration,
                    icon: const Icon(Icons.tune),
                    label: const Text('Enviar calibração para EEPROM'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
