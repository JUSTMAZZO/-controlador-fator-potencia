# Pinagem e Protocolo — Ponte Wi-Fi ESP32 ↔ Arduino Uno

O **ESP32** atua exclusivamente como **comunicador Wi-Fi** (ponto de acesso `SoftAP` + servidor HTTP/JSON para o app Flutter). Toda a medição AC (`A0`/`A1`), LCD I2C (`A4`/`A5`) e chaveamento dos relés (`D4`–`D8`) continuam no **Arduino Uno**.

## 1. Ligação Física (UART a 9600 bps)

> **Atenção:** os pinos do ESP32 operam em **3,3 V** (não toleram 5 V). Use divisor resistivo no caminho `Uno TX → ESP32 RX2`.

| Arduino Uno | Adaptação de nível | ESP32 DevKit |
|---|---|---|
| **D3** (`SoftwareSerial` TX, 5 V) | **Divisor resistivo:** `1 kΩ` (D3 → GPIO16) + `2 kΩ` (GPIO16 → GND) ≈ 3,33 V | **GPIO16** (`RX2`, 3,3 V) |
| **D2** (`SoftwareSerial` RX) | Ligação direta (3,3 V é lido como `HIGH` pelo Uno) | **GPIO17** (`TX2`, 3,3 V) |
| **GND** | Interligado | **GND** |

## 2. Alimentação do ESP32

- **Não** alimente o ESP32 pelo pino `3.3V` do Arduino Uno (ele não suporta os picos de corrente do Wi-Fi).
- Ligue o pino **`VIN` (ou `5V`)** do ESP32 diretamente nos **`+5 V` da fonte externa `5 V / 2 A`**, mantendo o **GND comum** entre fonte, Uno, módulo relé e ESP32.

## 3. Rede Wi-Fi (`SoftAP`) e Endpoints HTTP

- **SSID padrão:** `ControladorFP-UFMT`
- **Senha padrão:** `12345678`
- **IP padrão:** `192.168.4.1` (porta `80`)

| Método | Rota | Corpo / Retorno |
|---|---|---|
| `GET` | `/api/status` | JSON com `v`, `i`, `p`, `s`, `fp`, `cap_uf`, `estagios`, `auto`, `v_cal`, `i_cal`, `fase_cal`, `uno_online`, `age_ms` |
| `POST` | `/api/mode` | `{"auto": true}` ou `{"auto": false}` |
| `POST` | `/api/cap` | `{"cap_uf": 0..30}` (usado no modo manual) |
| `POST` | `/api/cal` | `{"v_cal": 234.26, "i_cal": 15.15, "fase_cal": 1.70}` |

## 4. Protocolo Serial Uno ↔ ESP32

- **Uno → ESP32:** `$V,I,P,S,FP,C,AUTO,V_CAL,I_CAL,FASE_CAL\n`
- **ESP32 → Uno:**
  - `MODE:AUTO` / `MODE:MAN`
  - `CAP:<0..30>`
  - `CAL:<V_CAL>,<I_CAL>,<FASE_CAL>`
