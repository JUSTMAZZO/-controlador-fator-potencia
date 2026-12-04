/*
 * Teste LCD 16x2 I2C — usa biblioteca hd44780 (auto-detecta o backpack)
 *
 * INSTALAR NA ARDUINO IDE:
 *   Sketch → Incluir Biblioteca → Gerenciar Bibliotecas
 *   Busque e instale: "hd44780" (autor Bill Perry)
 *
 * Ligação Uno:
 *   VCC→5V  GND→GND  SDA→A4  SCL→A5
 *
 * Se a luz de fundo acender e NÃO houver letras:
 *   GIRE DEVAGAR o trimpot AZUL no módulo I2C até aparecer o texto.
 *
 * Monitor Serial: 9600
 */

#include <Wire.h>
#include <hd44780.h>
#include <hd44780ioClass/hd44780_I2Cexp.h>

hd44780_I2Cexp lcd; // detecta endereço e pinagem sozinho

void setup() {
  Serial.begin(9600);
  delay(300);
  Serial.println(F("TesteLCD + hd44780"));

  Wire.begin();
  Serial.println(F("Scanner I2C:"));
  for (uint8_t a = 1; a < 127; a++) {
    Wire.beginTransmission(a);
    if (Wire.endTransmission() == 0) {
      Serial.print(F("  0x"));
      if (a < 16) Serial.print('0');
      Serial.println(a, HEX);
    }
  }

  int status = lcd.begin(16, 2);
  if (status != 0) {
    Serial.print(F("Falha lcd.begin status="));
    Serial.println(status);
    Serial.println(F("Instale a biblioteca hd44780 (Bill Perry)."));
    return;
  }

  lcd.backlight();
  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("LCD FUNCIONANDO");
  lcd.setCursor(0, 1);
  lcd.print("Ajuste trimpot");

  Serial.println(F("OK: texto enviado ao LCD."));
  Serial.println(F("Sem letras? GIRE o trimpot azul do modulo I2C."));
}

void loop() {
  static unsigned long t0 = 0;
  static bool estado = false;
  if (millis() - t0 < 1000) return;
  t0 = millis();
  estado = !estado;

  lcd.setCursor(0, 0);
  if (estado) {
    lcd.print("LINHA 1 *******");
  } else {
    lcd.print("LINHA 1 .......");
  }
  lcd.setCursor(0, 1);
  lcd.print("I2C OK  contraste");

  // Pisca backlight para confirmar que o modulo recebe comando
  if (estado) lcd.backlight();
  else lcd.noBacklight();
}
