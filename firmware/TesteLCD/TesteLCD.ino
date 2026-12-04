/*
 * Teste do LCD 16x2 I2C — use este sketch se o display não mostrar nada.
 *
 * Ligação OBRIGATÓRIA (Arduino Uno):
 *   LCD VCC → 5V
 *   LCD GND → GND
 *   LCD SDA → A4
 *   LCD SCL → A5
 *
 * Abra o Monitor Serial a 9600 baud e siga as mensagens.
 *
 * Se o backlight acender mas não houver texto:
 *   gire o trimpot AZUL no módulo I2C (contraste) até aparecerem os caracteres.
 *
 * Biblioteca: LiquidCrystal_I2C (Frank de Brabander ou compatível)
 */

#include <Wire.h>
#include <LiquidCrystal_I2C.h>

uint8_t enderecos[8];
int qtd = 0;

void escanearI2C() {
  qtd = 0;
  Serial.println(F("=== Scanner I2C (A4=SDA, A5=SCL) ==="));
  for (uint8_t addr = 1; addr < 127; addr++) {
    Wire.beginTransmission(addr);
    uint8_t err = Wire.endTransmission();
    if (err == 0) {
      Serial.print(F("Dispositivo em 0x"));
      if (addr < 16) Serial.print('0');
      Serial.println(addr, HEX);
      if (qtd < 8) enderecos[qtd++] = addr;
    }
  }
  if (qtd == 0) {
    Serial.println(F("NENHUM dispositivo I2C encontrado."));
    Serial.println(F("Verifique: VCC=5V, GND, SDA=A4, SCL=A5, cabo firme."));
  } else {
    Serial.print(F("Total: "));
    Serial.println(qtd);
  }
}

bool testarLCD(uint8_t addr) {
  Serial.print(F("Testando LCD em 0x"));
  if (addr < 16) Serial.print('0');
  Serial.println(addr, HEX);

  LiquidCrystal_I2C lcd(addr, 16, 2);

  // Algumas libs usam init(), outras begin()
  lcd.init();
  lcd.begin(16, 2);
  lcd.backlight();
  lcd.clear();
  delay(100);

  lcd.setCursor(0, 0);
  lcd.print("LCD OK 0x");
  lcd.print(addr, HEX);
  lcd.setCursor(0, 1);
  lcd.print("Gire o trimpot");

  delay(500);
  // Pisca backlight para confirmar hardware
  lcd.noBacklight();
  delay(300);
  lcd.backlight();
  delay(300);

  Serial.println(F("  -> Comandos enviados. Veja o display."));
  Serial.println(F("  -> Sem texto? GIRE o trimpot azul do modulo I2C."));
  return true;
}

void setup() {
  Serial.begin(9600);
  delay(500);
  Wire.begin();

  Serial.println();
  Serial.println(F("TesteLCD — Arduino Uno"));
  escanearI2C();

  if (qtd == 0) {
    // Tenta endereços comuns mesmo assim (às vezes scanner falha com pull-up fraco)
    Serial.println(F("Tentando 0x27 e 0x3F mesmo assim..."));
    testarLCD(0x27);
    delay(2000);
    testarLCD(0x3F);
  } else {
    for (int i = 0; i < qtd; i++) {
      testarLCD(enderecos[i]);
      delay(2500);
    }
  }

  Serial.println(F("Fim do teste. Deixe ligado e ajuste o contraste."));
}

void loop() {
  // Mantém última tentativa piscando a mensagem a cada 3s nos endereços achados
  static unsigned long t = 0;
  if (millis() - t < 3000) return;
  t = millis();

  uint8_t lista[2] = {0x27, 0x3F};
  uint8_t *usar = (qtd > 0) ? enderecos : lista;
  int n = (qtd > 0) ? qtd : 2;

  for (int i = 0; i < n; i++) {
    LiquidCrystal_I2C lcd(usar[i], 16, 2);
    lcd.init();
    lcd.backlight();
    lcd.setCursor(0, 0);
    lcd.print("Linha 1 OK     ");
    lcd.setCursor(0, 1);
    lcd.print("Linha 2 OK     ");
  }
}
