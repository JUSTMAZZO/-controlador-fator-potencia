# Checklist — Circuito de Baixa Tensão (5 V)

**Regra:** monte e valide este lado **antes** de conectar 127 V / 220 V AC.

## Alimentação

| ✓ | Ligação |
|---|---------|
| ☐ | Fonte 5 V / 2 A ligada; polaridade correta |
| ☐ | GND da fonte compartilhado com GND do Arduino |
| ☐ | Arduino alimentado por USB **ou** 5 V da fonte |

## ZMPT101B (tensão)

| ✓ | Pino do módulo | Destino |
|---|----------------|---------|
| ☐ | VCC | 5 V (Arduino) |
| ☐ | GND | GND |
| ☐ | OUT | **A0** |

## ACS712 (corrente)

| ✓ | Pino do módulo | Destino |
|---|----------------|---------|
| ☐ | VCC | 5 V (Arduino) |
| ☐ | GND | GND |
| ☐ | OUT | **A1** |

> O fio de fase AC (série) só entra na Etapa AC — aqui só a parte de sinal 5 V.

## LCD 16x2 I2C

| ✓ | Pino do módulo | Destino |
|---|----------------|---------|
| ☐ | VCC | 5 V |
| ☐ | GND | GND |
| ☐ | SDA | **A4** |
| ☐ | SCL | **A5** |

## Módulo relé 8 canais (só lógica — 5 estágios)

| ✓ | Entrada | Pino Arduino |
|---|---------|--------------|
| ☐ | IN1 → cap 1 μF | **D4** |
| ☐ | IN2 → cap 2 μF | **D5** |
| ☐ | IN3 → cap 4 μF | **D6** |
| ☐ | IN4 → cap 8 μF | **D7** |
| ☐ | IN5 → cap 15 μF | **D8** |

### Isolamento das bobinas (obrigatório)

| ✓ | Ação |
|---|------|
| ☐ | Remover jumper **VCC / JD-VCC** do módulo relé |
| ☐ | JD-VCC → +5 V da **fonte externa 2 A** |
| ☐ | GND do módulo relé → GND da fonte (comum com Arduino) |
| ☐ | VCC lógico do módulo → 5 V do Arduino (conforme silkscreen do módulo) |

## Validação sem rede AC

| ✓ | Teste |
|---|-------|
| ☐ | Upload de `CalibracaoSensores` ou `ControladorFP` |
| ☐ | LCD acende (backlight + texto) |
| ☐ | Monitor Serial a 9600 baud mostra leituras |
| ☐ | Com `acionarBanco` / teste manual, LEDs dos relés respondem a D4–D8 |
| ☐ | Em repouso, ACS712 OUT ≈ 2,5 V (ou leitura ADC ~512) |

**Não energize o circuito de potência enquanto houver jumpers soltos.**
