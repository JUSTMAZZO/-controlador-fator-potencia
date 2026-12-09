import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../models/telemetry.dart';

abstract class ControllerApiClient {
  Future<TelemetryData> fetchStatus();
  Future<void> setMode({required bool autoMode});
  Future<void> setCapacitance(int capUf);
  Future<void> sendCalibration({
    required double vCal,
    required double iCal,
    required double phaseCal,
  });
}

class ControllerApiException implements Exception {
  ControllerApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class HttpControllerApi implements ControllerApiClient {
  HttpControllerApi({
    required this.host,
    this.port = 80,
    http.Client? client,
    this.timeout = const Duration(milliseconds: 1800),
  }) : _client = client ?? http.Client();

  final String host;
  final int port;
  final http.Client _client;
  final Duration timeout;

  Uri _uri(String path) => Uri(scheme: 'http', host: host, port: port, path: path);

  @override
  Future<TelemetryData> fetchStatus() async {
    final response = await _client.get(_uri('/api/status')).timeout(timeout);
    if (response.statusCode != 200) {
      throw ControllerApiException('ESP32 respondeu HTTP ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw ControllerApiException('JSON inválido recebido do ESP32');
    }
    return TelemetryData.fromJson(decoded);
  }

  @override
  Future<void> setMode({required bool autoMode}) =>
      _postJson('/api/mode', {'auto': autoMode});

  @override
  Future<void> setCapacitance(int capUf) =>
      _postJson('/api/cap', {'cap_uf': capUf.clamp(0, kMaxCapacitanceUf)});

  @override
  Future<void> sendCalibration({
    required double vCal,
    required double iCal,
    required double phaseCal,
  }) =>
      _postJson('/api/cal', {
        'v_cal': vCal,
        'i_cal': iCal,
        'fase_cal': phaseCal,
      });

  Future<void> _postJson(String path, Map<String, Object> body) async {
    final response = await _client
        .post(
          _uri(path),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ControllerApiException('Falha ao enviar comando ($path): HTTP ${response.statusCode}');
    }
  }
}

/// Simulador de bancada monofásica 127 V / 60 Hz para demonstrações sem hardware ligado.
class SimulatedControllerApi implements ControllerApiClient {
  bool _autoMode = true;
  int _capUf = 0;
  double _vCal = 234.26;
  double _iCal = 15.15;
  double _phaseCal = 1.70;
  int _tick = 0;

  @override
  Future<TelemetryData> fetchStatus() async {
    _tick++;
    const v = 127.0;
    const freq = 60.0;
    // Carga indutiva simulada (~180 W, Q_carga ~ 160 VAr) variando suavemente.
    final pLoad = 175.0 + 12.0 * math.sin(_tick / 4.0);
    final qLoad = 155.0 + 18.0 * math.cos(_tick / 5.0);

    final qCap = _capUf * 1e-6 * 2.0 * math.pi * freq * v * v;
    final qNet = (qLoad - qCap).abs();
    final s = math.sqrt(pLoad * pLoad + qNet * qNet);
    final fp = s > 0 ? (pLoad / s).clamp(0.0, 1.0) : 1.0;
    final i = s / v;

    if (_autoMode && _tick % 3 == 0) {
      if (fp < kAneelMinPowerFactor) {
        final qNeeded = pLoad * (math.tan(math.acos(fp)) - math.tan(math.acos(kTargetPowerFactor)));
        final cReq = ((qNeeded / (2.0 * math.pi * freq * v * v)) * 1e6).round();
        _capUf = (_capUf + math.max<int>(1, cReq))
            .clamp(0, kMaxCapacitanceUf)
            .toInt();
      } else if (fp > 0.98 && _capUf > 0) {
        _capUf = (_capUf - 1).clamp(0, kMaxCapacitanceUf);
      }
    }

    return TelemetryData(
      voltageVrms: v + 0.4 * math.sin(_tick / 3.0),
      currentIrms: i,
      activePowerW: pLoad,
      apparentPowerVa: s,
      powerFactor: fp,
      capacitanceUf: _capUf,
      stagesActive: computeActiveStages(_capUf),
      isAutoMode: _autoMode,
      vCal: _vCal,
      iCal: _iCal,
      phaseCal: _phaseCal,
      unoOnline: true,
      ageMs: 120,
      timestamp: DateTime.now(),
    );
  }

  @override
  Future<void> setMode({required bool autoMode}) async {
    _autoMode = autoMode;
  }

  @override
  Future<void> setCapacitance(int capUf) async {
    _autoMode = false;
    _capUf = capUf.clamp(0, kMaxCapacitanceUf);
  }

  @override
  Future<void> sendCalibration({
    required double vCal,
    required double iCal,
    required double phaseCal,
  }) async {
    _vCal = vCal;
    _iCal = iCal;
    _phaseCal = phaseCal;
  }
}
