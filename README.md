# Controlador Automático de Fator de Potência

Projeto didático monofásico (127 V / 220 V, 60 Hz) com **Arduino Uno**, sensores analógicos **ZMPT101B** + **ACS712**, LCD I2C e banco capacitivo binário de 5 estágios (1–2–4–8–15 μF).

Quando o FP indutivo cai abaixo de **0,92** (ANEEL), o firmware calcula a capacitância para alvo **0,95** e aciona a combinação de relés.

## Conteúdo do repositório

```
controlador-fator-potencia/
├── README.md
├── .github/workflows/
│   └── build-apk.yml       ← CI para build/análise/testes do APK Flutter
├── docs/
│   ├── BOM.md              ← checklist de compras
│   ├── SETUP_IDE.md        ← Arduino IDE + bibliotecas
│   ├── PINAGEM_5V.md       ← montagem lado 5 V
│   ├── PINAGEM_AC.md       ← montagem lado rede AC
│   ├── PINAGEM_ESP32.md    ← ligação UART e protocolo ESP32 ↔ Uno
│   ├── CALIBRACAO.md       ← trimpot + V_CAL / I_CAL / FASE_CAL
│   └── TESTES.md           ← ensaios com carga indutiva
├── firmware/
│   ├── ControladorFP/      ← firmware completo (Uno + protocolo ESP32 + EEPROM)
│   ├── CalibracaoSensores/ ← sketch auxiliar (banco OFF)
│   ├── PonteWiFiESP32/     ← ponte SoftAP + API HTTP/JSON no ESP32
│   ├── SomenteCorrente/    ← teste isolado do ACS712
│   ├── DiagnosticoACS712/  ← diagnóstico bruto do ACS712
│   └── TesteLCD/           ← teste isolado do LCD I2C
├── app/                    ← aplicativo mobile Flutter (Monitor, Controle e Ajustes)
└── scripts/
    ├── compilar.ps1        ← valida build no Uno
    └── upload.ps1          ← grava sketch na porta COM
```

## Compilar / gravar

```powershell
cd C:\Users\DEIAF\Projects\controlador-fator-potencia
.\scripts\compilar.ps1
.\scripts\upload.ps1 -Sketch CalibracaoSensores -Port COMx
.\scripts\upload.ps1 -Sketch ControladorFP -Port COMx
```

## Ordem de execução (passo a passo)

1. Comprar materiais — `docs/BOM.md`
2. Instalar IDE e bibliotecas — `docs/SETUP_IDE.md`
3. Montar só 5 V e validar LCD/Serial — `docs/PINAGEM_5V.md`
4. Montar potência AC (disjuntor desligado) — `docs/PINAGEM_AC.md`
5. Calibrar com `CalibracaoSensores` — `docs/CALIBRACAO.md`
6. Gravar `ControladorFP` e testar — `docs/TESTES.md`
7. Conectar e gravar a ponte Wi-Fi ESP32 (`firmware/PonteWiFiESP32/`) — `docs/PINAGEM_ESP32.md`
8. Instalar e usar o app Flutter (`app/`) — `app/README.md`

## Pinagem rápida

| Função | Pino |
|--------|------|
| ZMPT101B OUT | A0 |
| ACS712 OUT | A1 |
| ESP32 RX2 / TX2 (UART 9600) | D3 (divisor 1 kΩ + 2 kΩ) / D2 |
| LCD SDA / SCL | A4 / A5 |
| Relés 1…5 (1/2/4/8/15 μF) | D4…D8 |
| Relé | LOW = ligado |

## Ponte Wi-Fi ESP32 e App Mobile (Flutter)

- **Rede SoftAP (ESP32):** SSID `ControladorFP-UFMT`, senha `12345678`, IP `192.168.4.1` (porta `80`).
- **Endpoints HTTP:** `GET /api/status`, `POST /api/mode`, `POST /api/cap` e `POST /api/cal` (calibração salva na `EEPROM` do Uno).
- **App Flutter (`app/`):** abas *Monitor* (gráfico com limites `0,92` ANEEL e `0,95` alvo), *Controle* (Automático/Manual e estágios `1–2–4–8–15 μF`) e *Ajustes* (IP/porta, vínculo Wi-Fi Android, calibração remota e **Modo Simulação** 127 V / 60 Hz para testar sem hardware).
- **Build do APK:** local (`flutter build apk --release` conforme `app/README.md`) ou automático via GitHub Actions (`.github/workflows/build-apk.yml`, artefato `controlador-fp-release-apk`).

## Segurança

Há tensão de rede. Trabalhe com o disjuntor desligado ao alterar fiação; isole fase/neutro do lado 5 V; não toque bornes energizados. Capacitores AC devem ser permanentes (250 V ou 440 VAC).

## Bibliotecas

- EmonLib (OpenEnergyMonitor)
- LiquidCrystal_I2C
- SoftwareSerial e EEPROM (nativas do core Arduino AVR)
- Core oficial ESP32 (`WiFi`, `WebServer`) para `firmware/PonteWiFiESP32/`
