import 'package:controlador_fp_app/models/telemetry.dart';
import 'package:controlador_fp_app/services/controller_api.dart';
import 'package:controlador_fp_app/state/controller_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingControllerApi implements ControllerApiClient {
  @override
  Future<TelemetryData> fetchStatus() async {
    throw ControllerApiException('Timeout de teste');
  }

  @override
  Future<void> sendCalibration({
    required double vCal,
    required double iCal,
    required double phaseCal,
  }) async {
    throw ControllerApiException('Falha ao calibrar');
  }

  @override
  Future<void> setCapacitance(int capUf) async {
    throw ControllerApiException('Falha ao acionar banco');
  }

  @override
  Future<void> setMode({required bool autoMode}) async {
    throw ControllerApiException('Falha ao alterar modo');
  }
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  group('ControllerState', () {
    test('refreshNow popula telemetria no modo simulacao e limita historico', () async {
      final state = ControllerState(simulationMode: true);
      addTearDown(state.dispose);

      for (var i = 0; i < ControllerState.maxHistoryPoints + 5; i++) {
        await state.refreshNow();
      }

      expect(state.latest, isNotNull);
      expect(state.isConnected, isTrue);
      expect(state.errorMessage, isNull);
      expect(state.history.length, ControllerState.maxHistoryPoints);
    });

    test('refreshNow registra erro quando API falha', () async {
      final state = ControllerState(apiClient: _FailingControllerApi());
      addTearDown(state.dispose);

      await state.refreshNow();

      expect(state.latest, isNull);
      expect(state.isConnected, isFalse);
      expect(state.errorMessage, isNotNull);
    });

    test('comandos de modo, capacitancia e calibracao atualizam telemetria', () async {
      final state = ControllerState(simulationMode: true);
      addTearDown(state.dispose);

      await state.refreshNow();
      await state.setAutoMode(false);
      expect(state.latest?.isAutoMode, isFalse);

      await state.setManualCapacitance(15);
      expect(state.latest?.isAutoMode, isFalse);
      expect(state.latest?.capacitanceUf, 15);

      await state.setAutoMode(true);
      expect(state.latest?.isAutoMode, isTrue);

      await state.sendCalibration(vCal: 230.0, iCal: 14.5, phaseCal: 1.65);
      expect(state.latest?.vCal, closeTo(230.0, 0.001));
      expect(state.latest?.iCal, closeTo(14.5, 0.001));
      expect(state.latest?.phaseCal, closeTo(1.65, 0.001));
    });

    test('updateConnection persiste configuracoes e init recarrega preferencias', () async {
      final state = ControllerState(simulationMode: true);
      addTearDown(state.dispose);

      await state.refreshNow();
      expect(state.history, isNotEmpty);

      await state.updateConnection(
        host: '192.168.4.2',
        port: 8080,
        simulationMode: true,
      );

      expect(state.host, '192.168.4.2');
      expect(state.port, 8080);
      expect(state.simulationMode, isTrue);
      expect(state.history.length, 1);

      final restored = ControllerState();
      addTearDown(restored.dispose);
      await restored.init();

      expect(restored.host, '192.168.4.2');
      expect(restored.port, 8080);
      expect(restored.simulationMode, isTrue);
      expect(restored.latest, isNotNull);
    });
  });
}
