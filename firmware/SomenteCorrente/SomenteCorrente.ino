/*
 * Medição somente com ACS712 (sem ZMPT101B)
 *
 * Ligações:
 *   ACS712 VCC → 5V | GND → GND | OUT → A1
 *   Fase da carga em série nos bornes de potência (IP+/IP-)
 *   LCD I2C: VCC→5V GND→GND SDA→A4 SCL→A5
 *
 * IMPORTANTE:
 * 1) Escolha o modelo do ACS712 em ACS712_MODELO abaixo (5, 20 ou 30).
 * 2) Faça o upload COM A LÂMPADA DESLIGADA (corrente zero) para o zero automático.
 * 3) Se Irms ainda oscilar um pouco no zero, aumente RUIDO_MAX_A.
 */

#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include "EmonLib.h"

// ====== AJUSTE AQUI ======
// Modelo impresso no módulo ACS712: 5, 20 ou 30
const int ACS712_MODELO = 20;

// Corrente abaixo disso (com carga desligada) é tratada como zero
const float RUIDO_MAX_A = 0.15;

const bool USAR_LCD = true;
// =========================

EnergyMonitor emon1;
const int PINO_CORRENTE = A1;
const int pinosRele[] = {4, 5, 6, 7, 8};

float I_CAL = 15.15;
uint8_t lcdAddr = 0;
bool lcdOk = false;
LiquidCrystal_I2C lcd(0x27, 16, 2);

float escolherICAL(int modelo) {
  // Valores típicos EmonLib + ACS712 (ajuste fino depois com alicate)
  if (modelo == 5) return 5.75;    // ~185 mV/A
  if (modelo == 30) return 17.0;   // ~66 mV/A
  return 11.0;                     // 20 A ~100 mV/A
}

uint8_t detectarLCD() {
  Serial.println(F("Buscando LCD I2C em A4/A5..."));
  for (uint8_t addr = 1; addr < 127; addr++) {
    Wire.beginTransmission(addr);
    if (Wire.endTransmission() == 0) {
      Serial.print(F("  I2C encontrado: 0x"));
      if (addr < 16) Serial.print('0');
      Serial.println(addr, HEX);

      // Endereços comuns de backpack LCD
      if (addr == 0x27 || addr == 0x3F || addr == 0x20 || addr == 0x38) {
        return addr;
      }
    }
  }
  return 0;
}

float mediaA1(int n) {
  long soma = 0;
  for (int i = 0; i < n; i++) {
    soma += analogRead(PINO_CORRENTE);
    delay(2);
  }
  return (float)soma / n;
}

void setup() {
  Serial.begin(9600);
  Wire.begin();

  for (int i = 0; i < 5; i++) {
    pinMode(pinosRele[i], OUTPUT);
    digitalWrite(pinosRele[i], HIGH);
  }

  I_CAL = escolherICAL(ACS712_MODELO);
  emon1.current(PINO_CORRENTE, I_CAL);

  Serial.println(F("=== Somente corrente (ACS712 em A1) ==="));
  Serial.print(F("Modelo ACS712-"));
  Serial.print(ACS712_MODELO);
  Serial.print(F("A | I_CAL="));
  Serial.println(I_CAL, 2);
  Serial.println(F("Deixe a LAMPADA DESLIGADA nos proximos 2s (zero)..."));
  delay(2000);

  // Zero automático: média de A1 sem corrente (deve ficar perto de 512)
  float zero = mediaA1(400);
  emon1.offsetI = zero;

  Serial.print(F("Offset A1 (zero) = "));
  Serial.print(zero, 1);
  Serial.println(F("  (ideal ~512)"));
  if (zero < 400 || zero > 600) {
    Serial.println(F("AVISO: offset longe de 512. Confira VCC/GND/OUT do ACS712."));
    Serial.println(F("  - OUT deve ir em A1"));
    Serial.println(F("  - VCC em 5V (nao 3.3V)"));
    Serial.println(F("  - GND comum com o Arduino"));
  }

  if (USAR_LCD) {
    lcdAddr = detectarLCD();
    if (lcdAddr != 0) {
      lcd = LiquidCrystal_I2C(lcdAddr, 16, 2);
      lcd.init();
      lcd.backlight();
      lcd.clear();
      lcd.print("ACS712 OK");
      lcd.setCursor(0, 1);
      lcd.print("I2C 0x");
      lcd.print(lcdAddr, HEX);
      lcdOk = true;
      delay(1500);
      lcd.clear();
    } else {
      Serial.println(F("LCD NAO encontrado. Confira:"));
      Serial.println(F("  VCC->5V  GND->GND  SDA->A4  SCL->A5"));
      Serial.println(F("  (alguns modulos precisam de jumpers A0/A1/A2)"));
    }
  }

  Serial.println(F("Pronto. Ligue a lampada para ver Irms."));
}

void loop() {
  double irms = emon1.calcIrms(1480);
  if (irms < RUIDO_MAX_A) irms = 0.0;

  int a1 = analogRead(PINO_CORRENTE);

  Serial.print(F("A1="));
  Serial.print(a1);
  Serial.print(F("  Irms="));
  Serial.print(irms, 3);
  Serial.println(F(" A"));

  if (lcdOk) {
    lcd.setCursor(0, 0);
    lcd.print("Irms:");
    lcd.print(irms, 3);
    lcd.print("A    ");

    lcd.setCursor(0, 1);
    lcd.print("A1:");
    lcd.print(a1);
    lcd.print(" 0:");
    lcd.print((int)emon1.offsetI);
    lcd.print("   ");
  }

  delay(400);
}
