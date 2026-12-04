# Lista de Materiais (BOM) — Checklist de Compra

Marque cada item conforme adquirir. Preferir ACS712 **20 A** se a carga de teste for motor/bomba.

| ✓ | Qtd | Componente | Especificação | Observação |
|---|-----|------------|---------------|------------|
| ☐ | 1 | Arduino Uno R3 | ATmega328P + cabo USB | Unidade de controle |
| ☐ | 1 | Sensor de tensão AC | ZMPT101B 0–250 V | OUT → A0 |
| ☐ | 1 | Sensor de corrente | ACS712 5 A **ou** 20 A | Preferir 20 A; OUT → A1 |
| ☐ | 1 | Módulo relé 5 V | 8 canais (usar 5) | Lógica invertida (LOW = ligado) |
| ☐ | 1 | Display LCD 16x2 | Backlight + interface I2C | Endereço 0x27 ou 0x3F |
| ☐ | 1 | Fonte chaveada | 5 V / 2 A bivolt | Bobinas dos relés + Arduino |
| ☐ | 6 | Bornes KRE 2 vias | Ou barra Sindal | Fase, neutro e sinais |
| ☐ | 2 | Kits jumpers | Macho×Fêmea e Macho×Macho | Prototipagem |
| ☐ | 1 | Disjuntor bipolar | 10 A ou 16 A curva C | Chave geral / proteção |
| ☐ | 1 | Capacitor AC | 1 μF, 250 V ou 440 VAC | Estágio binário 1 |
| ☐ | 1 | Capacitor AC | 2 μF, 250 V ou 440 VAC | Estágio binário 2 |
| ☐ | 1 | Capacitor AC | 4 μF, 250 V ou 440 VAC | Estágio binário 3 |
| ☐ | 1 | Capacitor AC | 8 μF, 250 V ou 440 VAC | Estágio binário 4 |
| ☐ | 1 | Capacitor AC | 15 μF, 250 V ou 440 VAC | Estágio binário 5 |
| ☐ | — | Cabo flexível | 1,5 mm² ou 2,5 mm² | Circuito de potência |
| ☐ | 1 | Base / caixa | MDF ou caixa plástica | Fixação mecânica |

## Capacitores — nota de dimensionamento

- Associação binária **1 + 2 + 4 + 8 + 15 μF** = até **30 μF**
- ~182 VAr em 127 V ou ~547 VAr em 220 V
- Ideal para: ventilador, motobomba fracionária, reator
- Cargas muito leves (&lt; 30 W): substituir por 1 / 1,5 / 2 / 3 / 5 μF

## Instrumentos necessários para calibração e teste

| ✓ | Item | Uso |
|---|------|-----|
| ☐ | Multímetro | Medir tensão RMS real |
| ☐ | Alicate amperímetro | Medir corrente RMS real |
| ☐ | Carga resistiva | Lâmpada halógena ~100 W ou ferro (FP ≈ 1) |
| ☐ | Carga indutiva | Ventilador / motor fracionário / reator |

## Registro de compra

| Data | Fornecedor | Itens | Valor (R$) |
|------|------------|-------|------------|
| | | | |
| | | | |
| | | **Total** | |
