import 'package:test/test.dart';

import 'package:controlador_fp_app/models/telemetry.dart';

void main() {
  group('computeActiveStages', () {
    test('calcula combinacao binaria gulosa 1-2-4-8-15 uF', () {
      expect(computeActiveStages(0), [false, false, false, false, false]);
      expect(computeActiveStages(1), [true, false, false, false, false]);
      expect(computeActiveStages(11), [true, true, false, true, false]);
      expect(computeActiveStages(15), [false, false, false, false, true]);
      expect(computeActiveStages(23), [false, false, false, true, true]);
      expect(computeActiveStages(30), [true, true, true, true, true]);
    });

    test('faz clamp fora do intervalo 0..30', () {
      expect(computeActiveStages(-5), [false, false, false, false, false]);
      expect(computeActiveStages(99), [true, true, true, true, true]);
    });
  });

  group('TelemetryData.fromJson', () {
    test('interpreta payload completo do ESP32 e calcula Q reativo', () {
      final t = TelemetryData.fromJson({
        'v': 127.4,
        'i': 2.0,
        'p': 200.0,
        's': 254.8,
        'fp': 0.785,
        'cap_uf': 12,
        'estagios': [false, false, true, true, false],
        'auto': true,
        'v_cal': 234.26,
        'i_cal': 15.15,
        'fase_cal': 1.70,
        'uno_online': true,
        'age_ms': 180,
      });

      expect(t.voltageVrms, closeTo(127.4, 0.01));
      expect(t.capacitanceUf, 12);
      expect(t.stagesActive, [false, false, true, true, false]);
      expect(t.isBelowAneelLimit, isTrue);
      expect(t.reactivePowerVar, closeTo(157.87, 0.2));
      expect(t.unoOnline, isTrue);
    });

    test('recalcula estagios quando array estagios estiver ausente', () {
      final t = TelemetryData.fromJson({
        'v': 220.0,
        'i': 1.0,
        'p': 210.0,
        's': 220.0,
        'fp': 0.955,
        'cap_uf': 19,
      });

      expect(t.stagesActive, [false, false, true, false, true]);
      expect(t.isBelowAneelLimit, isFalse);
    });
  });
}
