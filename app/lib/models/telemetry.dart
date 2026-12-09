import 'dart:math' as math;

/// Valores nominais dos 5 estágios capacitivos binários no Arduino Uno (D4..D8).
const List<int> kCapacitorStagesUf = [1, 2, 4, 8, 15];
const int kMaxCapacitanceUf = 30;
const double kAneelMinPowerFactor = 0.92;
const double kTargetPowerFactor = 0.95;

/// Calcula quais estágios [1, 2, 4, 8, 15] estão ligados pelo algoritmo guloso
/// idêntico ao firmware `acionarBanco()` em `ControladorFP.ino`.
List<bool> computeActiveStages(int capUf) {
  var remaining = capUf.clamp(0, kMaxCapacitanceUf);
  final active = List<bool>.filled(kCapacitorStagesUf.length, false);
  for (var i = kCapacitorStagesUf.length - 1; i >= 0; i--) {
    if (remaining >= kCapacitorStagesUf[i]) {
      active[i] = true;
      remaining -= kCapacitorStagesUf[i];
    }
  }
  return active;
}

/// Snapshot de telemetria recebido do ESP32 (`/api/status`).
class TelemetryData {
  const TelemetryData({
    required this.voltageVrms,
    required this.currentIrms,
    required this.activePowerW,
    required this.apparentPowerVa,
    required this.powerFactor,
    required this.capacitanceUf,
    required this.stagesActive,
    required this.isAutoMode,
    required this.vCal,
    required this.iCal,
    required this.phaseCal,
    required this.unoOnline,
    required this.ageMs,
    required this.timestamp,
  });

  final double voltageVrms;
  final double currentIrms;
  final double activePowerW;
  final double apparentPowerVa;
  final double powerFactor;
  final int capacitanceUf;
  final List<bool> stagesActive;
  final bool isAutoMode;
  final double vCal;
  final double iCal;
  final double phaseCal;
  final bool unoOnline;
  final int ageMs;
  final DateTime timestamp;

  /// Potência reativa estimada Q = sqrt(max(0, S^2 - P^2)) em VAr.
  double get reactivePowerVar {
    final diff = (apparentPowerVa * apparentPowerVa) - (activePowerW * activePowerW);
    return diff > 0 ? math.sqrt(diff) : 0.0;
  }

  bool get isBelowAneelLimit => powerFactor < kAneelMinPowerFactor && activePowerW > 5.0;

  factory TelemetryData.fromJson(Map<String, dynamic> json, {DateTime? now}) {
    final cap = (json['cap_uf'] as num?)?.round().clamp(0, kMaxCapacitanceUf) ?? 0;
    final rawStages = json['estagios'];
    List<bool> stages;
    if (rawStages is List && rawStages.length == kCapacitorStagesUf.length) {
      stages = rawStages.map((e) => e == true).toList(growable: false);
    } else {
      stages = computeActiveStages(cap);
    }

    return TelemetryData(
      voltageVrms: (json['v'] as num?)?.toDouble() ?? 0.0,
      currentIrms: (json['i'] as num?)?.toDouble() ?? 0.0,
      activePowerW: (json['p'] as num?)?.toDouble() ?? 0.0,
      apparentPowerVa: (json['s'] as num?)?.toDouble() ?? 0.0,
      powerFactor: ((json['fp'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
      capacitanceUf: cap,
      stagesActive: stages,
      isAutoMode: json['auto'] as bool? ?? true,
      vCal: (json['v_cal'] as num?)?.toDouble() ?? 234.26,
      iCal: (json['i_cal'] as num?)?.toDouble() ?? 15.15,
      phaseCal: (json['fase_cal'] as num?)?.toDouble() ?? 1.70,
      unoOnline: json['uno_online'] as bool? ?? false,
      ageMs: (json['age_ms'] as num?)?.round() ?? 0,
      timestamp: now ?? DateTime.now(),
    );
  }
}
