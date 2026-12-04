# Pinagem detalhada — porta a porta

Cada linha = **um fio**. Ligue exatamente as portas nomeadas.

---

## 1. Sensor de tensão ZMPT101B ↔ Arduino

| # | Porta no ZMPT101B | Porta no Arduino | Tipo de fio |
|---|-------------------|------------------|-------------|
| 1 | **VCC** | **5V** | Alimentação + |
| 2 | **GND** | **GND** | Alimentação − (terra) |
| 3 | **OUT** | **A0** | Sinal analógico |

Portas AC do ZMPT (não vão no Arduino):

| Porta no ZMPT101B | Destino |
|-------------------|---------|
| **L** (ou VCC AC / Phase) | Fase na **saída** do disjuntor |
| **N** (ou Neutral) | Neutro na **saída** do disjuntor |

> O silkscreen pode dizer `VCC / GND / OUT` no lado DC e `L / N` (ou bornes parafusáveis) no lado AC.

---

## 2. Sensor de corrente ACS712 ↔ Arduino

| # | Porta no ACS712 | Porta no Arduino | Tipo de fio |
|---|-----------------|------------------|-------------|
| 1 | **VCC** | **5V** | Alimentação + |
| 2 | **GND** | **GND** | Terra |
| 3 | **OUT** | **A1** | Sinal analógico |

Portas de potência do ACS712 (não vão no Arduino):

| Porta no ACS712 | Destino |
|-----------------|---------|
| Borne **IP+** (entrada, borne verde) | Fase vinda da **saída** do disjuntor |
| Borne **IP−** (saída) | Barramento de **fase medida** (carga + COM dos relés) |

> Em alguns módulos os bornes são só “IN” e “OUT” sem IP+/IP−. O fio da fase **entra** por um e **sai** pelo outro (série).

---

## 3. Display LCD 16x2 com módulo I2C ↔ Arduino

| # | Porta no módulo I2C do LCD | Porta no Arduino | Tipo de fio |
|---|----------------------------|------------------|-------------|
| 1 | **VCC** (ou VDD) | **5V** | Alimentação + |
| 2 | **GND** | **GND** | Terra |
| 3 | **SDA** | **A4** | Dados I2C |
| 4 | **SCL** | **A5** | Clock I2C |

> No Arduino Uno, A4 = SDA e A5 = SCL. Não use os pinos digitais 20/21 (esses são do Mega).

---

## 4. Módulo relé 8 canais ↔ Arduino (entradas de comando)

Use só os canais 1 a 5:

| # | Porta no módulo relé | Porta no Arduino | Capacitor associado |
|---|----------------------|------------------|---------------------|
| 1 | **IN1** | **D4** (pino digital 4) | 1 μF |
| 2 | **IN2** | **D5** (pino digital 5) | 2 μF |
| 3 | **IN3** | **D6** (pino digital 6) | 4 μF |
| 4 | **IN4** | **D7** (pino digital 7) | 8 μF |
| 5 | **IN5** | **D8** (pino digital 8) | 15 μF |

Lógica: **nível LOW** no Arduino = relé **ligado** (contato NO fecha).

### Alimentação lógica e das bobinas do relé

| # | Porta no módulo relé | Destino | Observação |
|---|----------------------|---------|------------|
| 6 | **VCC** (lado lógico / opto) | **5V** do Arduino | Controle dos optoacopladores |
| 7 | **GND** (lado lógico) | **GND** do Arduino | Terra comum |
| 8 | **JD-VCC** | **+5V** da fonte externa 2 A | Bobinas dos relés |
| 9 | **GND** (junto ao JD-VCC) | **GND** da fonte externa | Mesmo terra que o Arduino |

| Ação obrigatória | Detalhe |
|------------------|---------|
| Remover jumper **VCC ↔ JD-VCC** | Isola a alimentação das bobinas da lógica do Arduino |

---

## 5. Contatos de potência dos relés (não são pinos do Arduino)

Para cada canal 1…5:

| Porta no relé | Destino |
|---------------|---------|
| **COM** (comum) | Barramento de **fase medida** (saída do ACS712) |
| **NO** (normalmente aberto) | Um terminal do capacitor daquele estágio |
| **NC** (normalmente fechado) | **Não usar** neste projeto |

| Capacitor | Outro terminal |
|-----------|----------------|
| 1 μF, 2 μF, 4 μF, 8 μF, 15 μF | Todos no **Neutro** |

---

## 6. Fonte 5 V / 2 A

| Porta da fonte | Destino |
|----------------|---------|
| **+5V** (V+) | **JD-VCC** do módulo relé (e opcionalmente 5V do Arduino se não usar USB) |
| **GND** (V−) | **GND** do módulo relé + **GND** do Arduino (terra comum) |

---

## Mapa rápido: o que entra em cada pino do Arduino

| Pino Arduino | Equipamento | Porta do equipamento |
|--------------|-------------|----------------------|
| **5V** | ZMPT101B, ACS712, LCD I2C, VCC lógico do relé | VCC / VCC / VCC / VCC |
| **GND** | ZMPT101B, ACS712, LCD I2C, GND relé, GND fonte | GND (todos em comum) |
| **A0** | ZMPT101B | **OUT** |
| **A1** | ACS712 | **OUT** |
| **A4** | LCD I2C | **SDA** |
| **A5** | LCD I2C | **SCL** |
| **D4** | Módulo relé | **IN1** (cap 1 μF) |
| **D5** | Módulo relé | **IN2** (cap 2 μF) |
| **D6** | Módulo relé | **IN3** (cap 4 μF) |
| **D7** | Módulo relé | **IN4** (cap 8 μF) |
| **D8** | Módulo relé | **IN5** (cap 15 μF) |

Pinos **não usados** neste projeto: D0–D3, D9–D13, A2, A3, VIN, 3.3V, AREF, IOREF, RESET (exceto reset manual).
