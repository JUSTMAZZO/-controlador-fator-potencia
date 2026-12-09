import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/telemetry.dart';
import '../services/controller_api.dart';
import '../services/wifi_binder.dart';

class ControllerState extends ChangeNotifier {
  ControllerState({
    String initialHost = '192.168.4.1',
    int initialPort = 80,
    bool simulationMode = false,
    ControllerApiClient? apiClient,
  })  : _host = initialHost,
        _port = initialPort,
        _simulationMode = simulationMode,
        _injectedApi = apiClient {
    _rebuildClient();
  }

  static const _prefHostKey = 'esp_host';
  static const _prefPortKey = 'esp_port';
  static const _prefSimKey = 'sim_mode';
  static const int maxHistoryPoints = 60;

  String _host;
  int _port;
  bool _simulationMode;
  final ControllerApiClient? _injectedApi;
  bool _wifiBound = false;
  bool _busyCommand = false;
  String? _errorMessage;
  TelemetryData? _latest;
  final List<TelemetryData> _history = [];

  late ControllerApiClient _api;
  Timer? _pollingTimer;

  String get host => _host;
  int get port => _port;
  bool get simulationMode => _simulationMode;
  bool get wifiBound => _wifiBound;
  bool get busyCommand => _busyCommand;
  String? get errorMessage => _errorMessage;
  TelemetryData? get latest => _latest;
  List<TelemetryData> get history => List.unmodifiable(_history);

  bool get isConnected =>
      _latest != null && _errorMessage == null && (_simulationMode || _latest!.unoOnline);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _host = prefs.getString(_prefHostKey) ?? _host;
    _port = prefs.getInt(_prefPortKey) ?? _port;
    _simulationMode = prefs.getBool(_prefSimKey) ?? _simulationMode;
    _rebuildClient();

    if (!_simulationMode) {
      _wifiBound = await WifiBinder.bindToWifi();
    }

    await refreshNow();
    startPolling();
  }

  void _rebuildClient() {
    _api = _injectedApi ??
        (_simulationMode
            ? SimulatedControllerApi()
            : HttpControllerApi(host: _host, port: _port));
  }

  void startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(
      const Duration(milliseconds: 1000),
      (_) => refreshNow(),
    );
  }

  Future<void> refreshNow() async {
    try {
      final data = await _api.fetchStatus();
      _latest = data;
      _errorMessage = null;
      _history.add(data);
      if (_history.length > maxHistoryPoints) {
        _history.removeAt(0);
      }
    } catch (e) {
      _errorMessage = _simulationMode
          ? e.toString()
          : 'Sem resposta de http://$_host:$_port (conecte no Wi-Fi ControladorFP-UFMT)';
    }
    notifyListeners();
  }

  Future<void> bindWifi() async {
    _wifiBound = await WifiBinder.bindToWifi();
    notifyListeners();
    await refreshNow();
  }

  Future<void> updateConnection({
    required String host,
    required int port,
    required bool simulationMode,
  }) async {
    _host = host.trim().isEmpty ? '192.168.4.1' : host.trim();
    _port = port <= 0 ? 80 : port;
    _simulationMode = simulationMode;
    _history.clear();
    _latest = null;
    _errorMessage = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefHostKey, _host);
    await prefs.setInt(_prefPortKey, _port);
    await prefs.setBool(_prefSimKey, _simulationMode);

    _rebuildClient();
    if (_simulationMode) {
      await WifiBinder.unbind();
      _wifiBound = false;
    } else {
      _wifiBound = await WifiBinder.bindToWifi();
    }
    notifyListeners();
    await refreshNow();
  }

  Future<void> setAutoMode(bool autoMode) async {
    await _runCommand(() => _api.setMode(autoMode: autoMode));
  }

  Future<void> setManualCapacitance(int capUf) async {
    await _runCommand(() => _api.setCapacitance(capUf));
  }

  Future<void> sendCalibration({
    required double vCal,
    required double iCal,
    required double phaseCal,
  }) async {
    await _runCommand(
      () => _api.sendCalibration(vCal: vCal, iCal: iCal, phaseCal: phaseCal),
    );
  }

  Future<void> _runCommand(Future<void> Function() action) async {
    _busyCommand = true;
    notifyListeners();
    try {
      await action();
      _errorMessage = null;
      await refreshNow();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _busyCommand = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }
}
