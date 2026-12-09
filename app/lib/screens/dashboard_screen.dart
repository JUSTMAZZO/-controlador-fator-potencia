import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/telemetry.dart';
import '../state/controller_state.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.state});

  final ControllerState state;

  @override
  Widget build(BuildContext context) {
    final telemetry = state.latest;
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: state.refreshNow,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ConnectionBanner(state: state),
          const SizedBox(height: 12),
          if (telemetry == null)
            _EmptyTelemetryCard(state: state)
          else ...[
            _PowerFactorCard(telemetry: telemetry),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.65,
              children: [
                _MetricCard(
                  label: 'Tensão RMS',
                  value: '${telemetry.voltageVrms.toStringAsFixed(1)} V',
                  icon: Icons.bolt,
                  color: theme.colorScheme.primary,
                ),
                _MetricCard(
                  label: 'Corrente RMS',
                  value: '${telemetry.currentIrms.toStringAsFixed(2)} A',
                  icon: Icons.waves,
                  color: Colors.cyan,
                ),
                _MetricCard(
                  label: 'Potência Ativa (P)',
                  value: '${telemetry.activePowerW.toStringAsFixed(1)} W',
                  icon: Icons.flash_on,
                  color: Colors.green,
                ),
                _MetricCard(
                  label: 'Potência Aparente (S)',
                  value: '${telemetry.apparentPowerVa.toStringAsFixed(1)} VA',
                  icon: Icons.speed,
                  color: Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _CapacitorBankCard(telemetry: telemetry),
            const SizedBox(height: 12),
            _PowerFactorChartCard(history: state.history),
          ],
        ],
      ),
    );
  }
}

class _ConnectionBanner extends StatelessWidget {
  const _ConnectionBanner({required this.state});

  final ControllerState state;

  @override
  Widget build(BuildContext context) {
    final ok = state.isConnected;
    final label = state.simulationMode
        ? 'Modo Simulação (bancada virtual 127 V / 60 Hz)'
        : ok
            ? 'Conectado ao ESP32 (${state.host}) • Uno online'
            : (state.errorMessage ?? 'Aguardando telemetria do Arduino Uno...');

    return Material(
      color: ok
          ? Colors.green.withValues(alpha: 0.14)
          : Colors.amber.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(
              ok ? Icons.wifi : Icons.wifi_off,
              color: ok ? Colors.green : Colors.amber,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            if (!state.simulationMode && !ok)
              TextButton(
                onPressed: state.bindWifi,
                child: const Text('Vincular Wi-Fi'),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTelemetryCard extends StatelessWidget {
  const _EmptyTelemetryCard({required this.state});

  final ControllerState state;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.router_outlined, size: 42),
            const SizedBox(height: 12),
            Text(
              'Nenhuma leitura recebida ainda',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            const Text(
              'Conecte o celular no Wi-Fi "ControladorFP-UFMT" ou ative o Modo Simulação na aba Ajustes para testar o app.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => state.updateConnection(
                host: state.host,
                port: state.port,
                simulationMode: true,
              ),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Testar no Modo Simulação'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PowerFactorCard extends StatelessWidget {
  const _PowerFactorCard({required this.telemetry});

  final TelemetryData telemetry;

  @override
  Widget build(BuildContext context) {
    final fp = telemetry.powerFactor;
    final Color statusColor;
    final String statusText;
    if (telemetry.isBelowAneelLimit) {
      statusColor = Colors.redAccent;
      statusText = 'Abaixo do mínimo ANEEL (0,92)';
    } else if (fp < kTargetPowerFactor) {
      statusColor = Colors.amber;
      statusText = 'Dentro da faixa mínima (alvo 0,95)';
    } else {
      statusColor = Colors.greenAccent.shade400;
      statusText = 'Fator de potência corrigido';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Fator de Potência (FP)',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    fp.toStringAsFixed(3),
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    statusText,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Chip(
                  label: Text(telemetry.isAutoMode ? 'AUTO' : 'MANUAL'),
                  backgroundColor: telemetry.isAutoMode
                      ? Colors.blue.withValues(alpha: 0.18)
                      : Colors.deepOrange.withValues(alpha: 0.20),
                ),
                const SizedBox(height: 6),
                Text(
                  'Q ≈ ${telemetry.reactivePowerVar.toStringAsFixed(0)} VAr',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.labelMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CapacitorBankCard extends StatelessWidget {
  const _CapacitorBankCard({required this.telemetry});

  final TelemetryData telemetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Banco Capacitivo (D4–D8)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${telemetry.capacitanceUf} / $kMaxCapacitanceUf μF',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(kCapacitorStagesUf.length, (i) {
                final active = telemetry.stagesActive[i];
                final uf = kCapacitorStagesUf[i];
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: active
                          ? Colors.green.withValues(alpha: 0.22)
                          : Colors.grey.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: active ? Colors.green : Colors.grey.shade700,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$uf μF',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          active ? 'ON' : 'OFF',
                          style: TextStyle(
                            fontSize: 11,
                            color: active ? Colors.greenAccent : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _PowerFactorChartCard extends StatelessWidget {
  const _PowerFactorChartCard({required this.history});

  final List<TelemetryData> history;

  @override
  Widget build(BuildContext context) {
    final spots = List<FlSpot>.generate(
      history.length,
      (i) => FlSpot(i.toDouble(), history[i].powerFactor),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Histórico do Fator de Potência',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 190,
              child: LineChart(
                LineChartData(
                  minY: 0.4,
                  maxY: 1.02,
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 38,
                        interval: 0.15,
                        getTitlesWidget: (v, _) => Text(
                          v.toStringAsFixed(2),
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                  ),
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: kAneelMinPowerFactor,
                        color: Colors.amber,
                        strokeWidth: 1.4,
                        dashArray: [6, 4],
                      ),
                      HorizontalLine(
                        y: kTargetPowerFactor,
                        color: Colors.greenAccent,
                        strokeWidth: 1.2,
                        dashArray: [4, 4],
                      ),
                    ],
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots.isEmpty ? const [FlSpot(0, 1.0)] : spots,
                      isCurved: true,
                      color: Theme.of(context).colorScheme.primary,
                      barWidth: 2.5,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
