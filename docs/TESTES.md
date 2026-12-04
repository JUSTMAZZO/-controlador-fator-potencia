# Plano de Testes — Correção Automática do FP

## Critério de sucesso

- Com carga indutiva e FP inicial &lt; 0,92, após estabilização (≥ 3 s): **FP ≥ 0,92**
- Sem chaveamento contínuo dos relés (histerese de 3 s)
- Capacitância limitada a **0…30 μF**
- Sem sobrecompensação persistente (FP capacitivo alto com banco máximo)

## Preparação

| ✓ | Check |
|---|-------|
| ☐ | Calibração concluída (`docs/CALIBRACAO.md`) |
| ☐ | `ControladorFP` gravado no Uno |
| ☐ | Carga indutiva pronta (ventilador / motor / reator) |
| ☐ | Serial 9600 aberto para log |

## Ensaio 1 — Só medição com carga indutiva

| ✓ | Passo | Resultado esperado |
|---|-------|--------------------|
| ☐ | Ligar carga indutiva com banco em 0 | FP tipicamente &lt; 0,92 |
| ☐ | Anotar V, I, P, FP no LCD/Serial | Valores estáveis |

## Ensaio 2 — Correção automática

| ✓ | Passo | Resultado esperado |
|---|-------|--------------------|
| ☐ | Aguardar ≥ 3 s com FP &lt; 0,92 | Relés chaveiam combinação binária |
| ☐ | Observar `C:XXuF` no LCD | C aumenta |
| ☐ | FP sobe em direção a 0,95 | FP ≥ 0,92 após estabilizar |
| ☐ | Relés param de oscilar | Intervalo ≥ 3 s entre manobras |

## Ensaio 3 — Variação de carga

| ✓ | Passo | Resultado esperado |
|---|-------|--------------------|
| ☐ | Desligar a carga indutiva | Banco reduz / zera com o tempo |
| ☐ | Religar / adicionar segunda carga | Banco reajusta sem oscilação |

## Ensaio 4 — Limites

| ✓ | Passo | Resultado esperado |
|---|-------|--------------------|
| ☐ | Carga leve demais para o banco | Não deve saturar em 30 μF sem necessidade |
| ☐ | Se FP &gt; 0,98 com banco &gt; 0 | Firmware reduz 1 μF (anti-sobrecompensação) |

## Tabela de resultados (preencher)

| Carga | FP sem banco | C (μF) ativos | FP com banco | Estágios (1/2/4/8/15) | OK? |
|-------|--------------|---------------|--------------|------------------------|-----|
| | | | | | ☐ |
| | | | | | ☐ |
| | | | | | ☐ |
| | | | | | ☐ |

## Observações / falhas

| Data | Problema | Causa provável | Correção |
|------|----------|----------------|----------|
| | | | |

## Segurança ao final do ensaio

| ✓ | Ação |
|---|------|
| ☐ | Desligar disjuntor |
| ☐ | Aguardar descarga dos capacitores antes de tocar bornes |
| ☐ | Guardar constantes de calibração e esta tabela |
