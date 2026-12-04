# Procedimento de Calibração

Execute **antes** de habilitar o chaveamento automático dos capacitores.
Use o sketch `firmware/CalibracaoSensores/` (banco forçado em OFF).

## Pré-requisitos

| ✓ | Item |
|---|------|
| ☐ | Circuito 5 V validado (`docs/PINAGEM_5V.md`) |
| ☐ | Circuito AC montado com disjuntor (`docs/PINAGEM_AC.md`) |
| ☐ | Multímetro e alicate amperímetro |
| ☐ | Carga **resistiva** pura (lâmpada halógena ~100 W ou ferro) |
| ☐ | Monitor Serial a **9600** baud |

## Etapa 1 — Ganho do ZMPT101B (trimpot)

| ✓ | Passo |
|---|-------|
| ☐ | Upload de `CalibracaoSensores` |
| ☐ | Ligar disjuntor; relés devem permanecer desligados |
| ☐ | No Serial, observar `A0 [min-max]` |
| ☐ | Girar o trimpot azul do ZMPT até min≈150 e max≈870 |
| ☐ | Confirmar que **não** satura em 0 nem em 1023 |

## Etapa 2 — V_CAL e I_CAL

| ✓ | Passo |
|---|-------|
| ☐ | Ligar carga resistiva conhecida |
| ☐ | Medir tensão real com multímetro → V_real |
| ☐ | Medir corrente real com alicate → I_real |
| ☐ | Comparar com `V=` e `I=` no Serial/LCD |
| ☐ | Ajustar `V_CAL` e `I_CAL` no `.ino`, recompilar e enviar |
| ☐ | Repetir até LCD/Serial coincidir com os instrumentos (±2–3%) |

Fórmula prática:

- Se leitura de tensão estiver **baixa**: **aumente** `V_CAL`
- Se leitura de corrente estiver **baixa**: **aumente** `I_CAL`

## Etapa 3 — FASE_CAL (phase shift)

| ✓ | Passo |
|---|-------|
| ☐ | Manter carga resistiva (FP real ≈ 1,00) |
| ☐ | Observar `FP=` no Serial/LCD |
| ☐ | Ajustar `FASE_CAL` (tipicamente 1,2 a 2,0) |
| ☐ | Reenviar sketch até exibir **FP ≈ 1.00** (±0.02) |

## Registro final (copiar para ControladorFP.ino)

| Parâmetro | Valor final | Data |
|-----------|-------------|------|
| V_CAL | | |
| I_CAL | | |
| FASE_CAL | | |
| Tensão da rede (127/220) | | |
| Modelo ACS712 (5A/20A) | | |
| Endereço I2C LCD | 0x27 / 0x3F | |

## Após calibrar

1. Cole os três valores em `firmware/ControladorFP/ControladorFP.ino`
2. Confirme `CONTROLE_AUTOMATICO = true`
3. Faça upload do `ControladorFP`
4. Siga `docs/TESTES.md`
