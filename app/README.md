# App Mobile Flutter — Controlador FP (UFMT)

Aplicativo Flutter para monitoramento em tempo real, acionamento manual dos estágios capacitivos e calibração remota (`V_CAL`, `I_CAL`, `FASE_CAL`) comunicando via Wi-Fi com a ponte **ESP32** (`firmware/PonteWiFiESP32/`).

## Recursos implementados

- **Monitor (`dashboard_screen.dart`):** leitura de `FP`, `Vrms`, `Irms`, `P (W)`, `S (VA)`, `Q (VAr)`, status dos 5 estágios binários (`1–2–4–8–15 μF`) e gráfico em tempo real (`fl_chart`) com linhas de referência `0,92` (ANEEL) e `0,95` (alvo).
- **Controle (`control_screen.dart`):** alternância **Automático / Manual**, seleção individual dos estágios `D4`–`D8` e atalhos rápidos (`0`, `5`, `10`, `15`, `23`, `30 μF`).
- **Ajustes (`settings_screen.dart`):** configuração do IP/porta do ESP32 (`192.168.4.1:80`), **Modo Simulação** (bancada virtual 127 V / 60 Hz para demonstrar sem hardware), botão **Vincular Wi-Fi** (`ConnectivityManager.bindProcessToNetwork` no Android para redes `SoftAP` sem internet) e calibração remota salva na `EEPROM` do Arduino Uno.

## Como gerar o APK

### Opção 1 — Localmente (PC com Flutter SDK)
```bash
cd app
flutter pub get
flutter test
flutter build apk --release
```
O APK será gerado em `app/build/app/outputs/flutter-apk/app-release.apk`.

### Opção 2 — Automático via GitHub Actions
Ao enviar commits para `master`/`main` (ou disparar manualmente em *Actions → Build Android APK (Flutter)*), o workflow `.github/workflows/build-apk.yml` compila o projeto e disponibiliza o artefato `controlador-fp-release-apk` para baixar direto no celular.
