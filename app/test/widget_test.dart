import 'package:controlador_fp_app/main.dart';
import 'package:controlador_fp_app/state/controller_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('exibe estado vazio quando ainda nao ha telemetria', (tester) async {
    final state = ControllerState(simulationMode: true);
    addTearDown(state.dispose);

    await tester.pumpWidget(ControladorFpApp(state: state, autoInit: false));

    expect(find.text('Nenhuma leitura recebida ainda'), findsOneWidget);
    expect(find.text('Testar no Modo Simulação'), findsOneWidget);
  });

  testWidgets('navega pelas 3 abas no Modo Simulacao e executa comandos', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ControllerState(simulationMode: true);
    addTearDown(state.dispose);
    await state.refreshNow();

    await tester.pumpWidget(ControladorFpApp(state: state, autoInit: false));
    await tester.pumpAndSettle();

    expect(find.text('Fator de Potência (FP)'), findsOneWidget);
    expect(find.text('Tensão RMS'), findsOneWidget);
    expect(find.text('Corrente RMS'), findsOneWidget);
    expect(find.text('Potência Ativa (P)'), findsOneWidget);
    expect(find.text('Potência Aparente (S)'), findsOneWidget);
    expect(find.text('Banco Capacitivo (D4–D8)'), findsOneWidget);
    expect(find.text('Histórico do Fator de Potência'), findsOneWidget);

    await tester.tap(find.text('Controle'));
    await tester.pumpAndSettle();

    expect(find.text('Controle Automático (ANEEL ≥ 0,92 → 0,95)'), findsOneWidget);
    await tester.ensureVisible(find.text('15 μF'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15 μF'));
    await tester.pumpAndSettle();

    expect(state.latest?.isAutoMode, isFalse);
    expect(state.latest?.capacitanceUf, 15);

    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();

    expect(find.text('Conexão Wi-Fi (ESP32 Ponte)'), findsOneWidget);
    expect(find.text('Calibração Remota (EmonLib)'), findsOneWidget);
    await tester.ensureVisible(find.text('Enviar calibração para EEPROM'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enviar calibração para EEPROM'));
    await tester.pumpAndSettle();

    expect(
      find.text('Calibração enviada para o Arduino (salva na EEPROM).'),
      findsOneWidget,
    );
  });
}
