# Setup Arduino IDE e Bibliotecas

## 1. Instalar a Arduino IDE

1. Baixe em: https://www.arduino.cc/en/software
2. Instale a versão 2.x (Windows).
3. Conecte o Arduino Uno via USB e confirme que a porta COM aparece em **Ferramentas → Porta**.

## 2. Selecionar placa e porta

- **Placa:** Arduino Uno
- **Porta:** COMx (a que aparecer ao conectar o cabo USB)

## 3. Instalar bibliotecas

Em **Sketch → Incluir Biblioteca → Gerenciar Bibliotecas**, busque e instale:

| Biblioteca | Autor / origem | Uso |
|------------|----------------|-----|
| **EmonLib** | OpenEnergyMonitor | Vrms, Irms, potência e FP (`ControladorFP` / calibração) |
| **hd44780** | Bill Perry | LCD 16x2 I2C (`SomenteCorrente` / `TesteLCD`) — preferir esta |
| **LiquidCrystal_I2C** | Frank de Brabander (ou compatível) | Alternativa antiga; pode deixar tela em branco |

## 4. Sketches deste projeto

| Pasta | Função |
|-------|--------|
| `firmware/ControladorFP/` | Firmware completo (medição + controle do banco) |
| `firmware/CalibracaoSensores/` | Auxiliar: leitura bruta A0/A1 e calibração |

## 5. Ordem de upload recomendada

1. Faça upload de `CalibracaoSensores` **antes** de energizar o banco automático.
2. Ajuste trimpot / constantes conforme `docs/CALIBRACAO.md`.
3. Copie os valores finais de `V_CAL`, `I_CAL` e `FASE_CAL` para `ControladorFP.ino`.
4. Faça upload de `ControladorFP` e só então habilite testes com carga indutiva.

## 6. Arduino CLI (já preparado neste PC)

O `arduino-cli` 1.6.0 foi instalado em `%LOCALAPPDATA%\arduino-cli`, com:

- Core `arduino:avr` (Uno)
- Biblioteca **EmonLib** 1.1.0
- Biblioteca **LiquidCrystal I2C** 1.1.2

Compilar:

```powershell
.\scripts\compilar.ps1
```

Gravar no Uno (troque a porta):

```powershell
.\scripts\upload.ps1 -Sketch CalibracaoSensores -Port COM3
.\scripts\upload.ps1 -Sketch ControladorFP -Port COM3
```

Na Arduino IDE 2.x as mesmas bibliotecas aparecem se o diretório de libs do usuário for o padrão (`Documents\Arduino\libraries`).

## 7. Problemas comuns

| Sintoma | Solução |
|---------|---------|
| LCD em branco | Trocar endereço I2C de `0x27` para `0x3F` (ou vice-versa) |
| Porta COM não aparece | Reinstalar driver CH340/FTDI; trocar cabo USB |
| Erro de biblioteca | Confirmar nomes exatos no Gerenciador de Bibliotecas |
| Relés ligam ao reset | Normal em alguns módulos; o `setup()` força HIGH (desligado) |
