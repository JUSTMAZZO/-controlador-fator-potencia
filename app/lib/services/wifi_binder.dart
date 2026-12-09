import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Vincula o processo Android à rede Wi-Fi (necessário quando o SoftAP do ESP32
/// não possui acesso à internet e o sistema tentaria usar 4G/5G).
class WifiBinder {
  static const MethodChannel _channel = MethodChannel('br.ufmt.controlador_fp/network');

  static bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<bool> bindToWifi() async {
    if (!_isAndroid) return false;
    try {
      final result = await _channel.invokeMethod<bool>('bindToWifi');
      return result ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<void> unbind() async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod<bool>('unbindNetwork');
    } on PlatformException {
      // Ignora em plataformas/estados sem rede vinculada.
    } on MissingPluginException {
      // Ignora em testes unitários.
    }
  }
}
