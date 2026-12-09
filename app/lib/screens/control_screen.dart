import 'package:flutter/material.dart';

import '../models/telemetry.dart';
import '../state/controller_state.dart';

class ControlScreen extends StatefulWidget {
  const ControlScreen({super.key, required this.state});

  final ControllerState state;

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  final List<bool> _selected = List<bool>.filled(kCapacitorStagesUf.length, false);
  bool _syncedOnce = false;

  int get _selectedTotalUf {
    var total = 0;
    for (var i = 0; i < kCapacitorStagesUf.length; i++) {
      if (_selected[i]) total += kCapacitorStagesUf[i];
    }
    return total;
  }

  void _syncFromTelemetry(TelemetryData? t) {
    if (t == null || _syncedOnce) return;
    for (var i = 0; i < kCapacitorStagesUf.length; i++) {
      _selected[i] = t.stagesActive[i];
    }
    _syncedOnce = true;
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.state.latest;
    _syncFromTelemetry(t);
    final isAuto = t?.isAutoMode ?? true;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: SwitchListTile(
            title: const Text('Controle Automático (ANEEL ≥ 0,92 → 0,95)'),
            subtitle: Text(
              isAuto
                  ? 'Arduino Uno decide o banco automaticamente a cada 3 s.'
                  : 'Modo Manual ativo: você controla os estágios pelo app.',
            ),
            value: isAuto,
            onChanged: widget.state.busyCommand
                ? null
                : (v) => widget.state.setAutoMode(v),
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
                  'Acionamento Manual dos Estágios',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Selecione a combinação binária (1–2–4–8–15 μF) e envie para o Arduino Uno. '
                  'O comando coloca automaticamente o controlador em Modo Manual.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(kCapacitorStagesUf.length, (i) {
                    final uf = kCapacitorStagesUf[i];
                    return FilterChip(
                      label: Text('Estágio ${i + 1}: $uf μF (D${4 + i})'),
                      selected: _selected[i],
                      onSelected: (value) {
                        setState(() => _selected[i] = value);
                      },
                    );
                  }),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total selecionado: $_selectedTotalUf μF',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    FilledButton.icon(
                      onPressed: widget.state.busyCommand
                          ? null
                          : () => widget.state.setManualCapacitance(_selectedTotalUf),
                      icon: const Icon(Icons.send),
                      label: const Text('Aplicar'),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Text(
                  'Atalhos rápidos de bancada',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [0, 5, 10, 15, 23, 30].map((cap) {
                    return OutlinedButton(
                      onPressed: widget.state.busyCommand
                          ? null
                          : () {
                              final stages = computeActiveStages(cap);
                              setState(() {
                                for (var i = 0; i < stages.length; i++) {
                                  _selected[i] = stages[i];
                                }
                              });
                              widget.state.setManualCapacitance(cap);
                            },
                      child: Text('$cap μF'),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
