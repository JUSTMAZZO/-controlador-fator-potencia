/*
 * Medição somente com ACS712 (sem ZMPT101B)
 * Sobe este sketch enquanto o sensor de tensão não chega.
 *
 * Ligações:
 *   ACS712 VCC → 5V
 *   ACS712 GND → GND
 *   ACS712 OUT → A1
 *   Fase da carga em série pelos bornes IP+/IP- (IN/OUT)
 *
 * LCD I2C (opcional):
 *   VCC→5V  GND→GND  SDA→A4  SCL→A5
 *   Se o LCD não aparecer, troque 0x27 por 0x3F
 *
 * Biblioteca: EmonLib (+ LiquidCrystal_I2C se usar LCD)
 *
 * Ajuste I_CAL com alicate amperímetro (carga conhecida).
 * ACS712-5A  → I_CAL típico ~5 a 10 (ajustar na bancada)
 * ACS712-20A → I_CAL típico ~10 a 20
 */

#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include "EmonLib.h"

// true = usa LCD; false = só Monitor Serial
const bool USAR_LCD = true;

LiquidCrystal_I2C lcd(0x27, 16, 2);
EnergyMonitor emon1;

const int PINO_CORRENTE = A1;

// Ajuste na calibração (comece por este valor e corrija)
float I_CAL = 15.15;  // ACS712-20A: ponto de partida
                      // ACS712-5A:  tente ~5.0 a 10.0

// Relés desligados (segurança enquanto não há controle completo)
const int pinosRele[] = {4, 5, 6, 7, 8};

void setup() {
  Serial.begin(9600);

  for (int i = 0; i < 5; i++) {
    pinMode(pinosRele[i], OUTPUT);
    digitalWrite(pinosRele[i], HIGH); // desligado
  }

  emon1.current(PINO_CORRENTE, I_CAL);

  if (USAR_LCD) {
    lcd.init();
    lcd.backlight();
    lcd.clear();
    lcd.print("ACS712 somente");
    lcd.setCursor(0, 1);
    lcd.print("Sem tensao/FP");
    delay(1500);
    lcd.clear();
  }

  Serial.println(F("=== Somente corrente (ACS712 em A1) ==="));
  Serial.println(F("FP e potencia exigem ZMPT em A0."));
  Serial.print(F("I_CAL atual = "));
  Serial.println(I_CAL, 2);
}

void loop() {
  // Amostragem RMS da corrente
  double irms = emon1.calcIrms(1480);

  int a1 = analogRead(PINO_CORRENTE);

  Serial.print(F("A1 bruto="));
  Serial.print(a1);
  Serial.print(F("  Irms="));
  Serial.print(irms, 3);
  Serial.println(F(" A"));

  if (USAR_LCD) {
    lcd.setCursor(0, 0);
    lcd.print("Irms: ");
    lcd.print(irms, 3);
    lcd.print(" A   ");

    lcd.setCursor(0, 1);
    lcd.print("A1:");
    lcd.print(a1);
    lcd.print(" CAL:");
    lcd.print(I_CAL, 1);
    lcd.print("  ");
  }

  delay(500);
}
