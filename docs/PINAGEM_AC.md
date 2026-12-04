# Checklist — Circuito de Potência AC (127 V / 220 V)

**PERIGO:** tensão de rede. Disjuntor **DESLIGADO** em toda montagem e alteração.
Se não tiver experiência com instalações elétricas, peça acompanhamento de pessoa habilitada.

## Ordem de montagem (disjuntor desligado)

### 1. Entrada geral

| ✓ | Passo |
|---|-------|
| ☐ | Fase e Neutro da tomada → bornes superiores do disjuntor bipolar 10 A/16 A |
| ☐ | Identificar fisicamente Fase e Neutro (fita / etiqueta) |

### 2. Sensor de tensão (paralelo)

| ✓ | Passo |
|---|-------|
| ☐ | Da **saída** do disjuntor, derivar Fase → borne **L** do ZMPT101B |
| ☐ | Da saída do disjuntor, derivar Neutro → borne **N** do ZMPT101B |

### 3. Sensor de corrente (série)

| ✓ | Passo |
|---|-------|
| ☐ | Fio da Fase (saída do disjuntor) → entrada (borne verde) do ACS712 |
| ☐ | Saída do ACS712 = **Barramento de Fase Medida** |

### 4. Carga e relés

| ✓ | Passo |
|---|-------|
| ☐ | Do Barramento de Fase Medida → alimentar a **carga de teste** |
| ☐ | Do Barramento de Fase Medida → pinos **COM** dos relés 1 a 5 |

### 5. Capacitores

| ✓ | Relé | Contato NO | Capacitor | Outro terminal |
|---|------|------------|-----------|----------------|
| ☐ | Canal 1 (IN1/D4) | NO | 1 μF | Neutro |
| ☐ | Canal 2 (IN2/D5) | NO | 2 μF | Neutro |
| ☐ | Canal 3 (IN3/D6) | NO | 4 μF | Neutro |
| ☐ | Canal 4 (IN4/D7) | NO | 8 μF | Neutro |
| ☐ | Canal 5 (IN5/D8) | NO | 15 μF | Neutro |

| ✓ | Confirmação |
|---|-------------|
| ☐ | Todos os segundos terminais dos capacitores no **mesmo** barramento de Neutro |
| ☐ | Capacitores são permanentes AC (250 V ou 440 VAC) — nunca eletrolíticos DC |
| ☐ | Bornes isolados; sem fios desencapados expostos |
| ☐ | Jumpers do lado 5 V firmes e longe dos bornes AC |

## Antes da primeira energização

| ✓ | Check |
|---|-------|
| ☐ | Firmware de calibração ou controlador com banco em 0 μF |
| ☐ | Multímetro: continuidade / curto entre Fase e Neutro **com disjuntor desligado** (não deve haver curto fora dos sensores) |
| ☐ | Área de trabalho seca; uma mão atrás das costas ao energizar pela primeira vez |
| ☐ | Ligar disjuntor e observar LCD / Serial — sem cheiro de queimado |

## Diagrama resumido

```
Tomada Fase/Neutro
        │
   [Disjuntor bipolar]
        │
        ├── paralelo → ZMPT101B (L/N)
        │
        └── Fase em série → ACS712 → Barramento Fase Medida
                                      ├── Carga (motor/ventilador)
                                      └── COM relés 1..5
                                            NO → C1..C5 → Neutro
```
