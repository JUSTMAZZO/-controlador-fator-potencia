/*
 * Sketch auxiliar de calibração — ZMPT101B (A0) + ACS712 (A1)
 *
 * Uso:
 * 1) Upload com relés DESLIGADOS (este sketch força D4–D8 em HIGH).
 * 2) Abra o Monitor Serial a 9600 baud.
 * 3) Etapa A: ajuste o trimpot do ZMPT até A0 oscilar ~150–870.
 * 4) Etapa B: com carga resistiva, ajuste V_CAL / I_CAL até bater com instrumentos.
 * 5) Etapa C: ajuste FASE_CAL até FP ≈ 1.00 na carga resistiva.
 * 6) Copie os valores finais para ControladorFP.ino
 *
 * Bibliotecas: EmonLib, LiquidCrystal_I2C
 */

#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include "EmonLib.h"

LiquidCrystal_I2C lcd(0x27, 16, 2);
EnergyMonitor emon1;

const int PINO_TENSAO = A0;
const int PINO_CORRENTE = A1;
const int pinosRele[] = {4, 5, 6, 7, 8};

// --- AJUSTE AQUI DURANTE A CALIBRAÇÃO ---
float V_CAL = 234.26;
float FASE_CAL = 1.70;
float I_CAL = 15.15;

unsigned long ultimoPrint = 0;
const unsigned long INTERVALO_MS = 500;

int a0Min = 1023;
int a0Max = 0;

void setup() {
  Serial.begin(9600);

  for (int i = 0; i < 5; i++) {
    pinMode(pinosRele[i], OUTPUT);
    digitalWrite(pinosRele[i], HIGH); // banco desligado
  }

  lcd.init();
  lcd.backlight();
  lcd.clear();
  lcd.print("Calibracao");
  lcd.setCursor(0, 1);
  lcd.print("Banco OFF");

  emon1.voltage(PINO_TENSAO, V_CAL, FASE_CAL);
  emon1.current(PINO_CORRENTE, I_CAL);

  Serial.println(F("=== Calibracao Sensores FP ==="));
  Serial.println(F("Reles D4-D8 em HIGH (desligados)"));
  Serial.println(F("1) Trimpot ZMPT: A0 min/max entre ~150 e ~870"));
  Serial.println(F("2) Ajuste V_CAL / I_CAL no codigo e reenvie"));
  Serial.println(F("3) Ajuste FASE_CAL ate FP~1.00 com carga resistiva"));
  delay(1500);
  lcd.clear();
}

void loop() {
  // Janela de pico A0 para ajuste do trimpot
  for (int i = 0; i < 200; i++) {
    int a0 = analogRead(PINO_TENSAO);
    if (a0 < a0Min) a0Min = a0;
    if (a0 > a0Max) a0Max = a0;
  }

  if (millis() - ultimoPrint < INTERVALO_MS) {
    return;
  }
  ultimoPrint = millis();

  emon1.calcVI(20, 2000);
  float vrms = emon1.Vrms;
  float irms = emon1.Irms;
  float p = emon1.realPower;
  float fp = emon1.powerFactor;
  if (isnan(fp) || isinf(fp)) fp = 0;
  if (fp > 1.0) fp = 1.0;

  int a0Now = analogRead(PINO_TENSAO);
  int a1Now = analogRead(PINO_CORRENTE);

  Serial.print(F("A0="));
  Serial.print(a0Now);
  Serial.print(F(" ["));
  Serial.print(a0Min);
  Serial.print(F("-"));
  Serial.print(a0Max);
  Serial.print(F("] A1="));
  Serial.print(a1Now);
  Serial.print(F(" | V="));
  Serial.print(vrms, 1);
  Serial.print(F(" I="));
  Serial.print(irms, 3);
  Serial.print(F(" P="));
  Serial.print(p, 1);
  Serial.print(F(" FP="));
  Serial.print(fp, 3);
  Serial.print(F(" | CAL V="));
  Serial.print(V_CAL, 2);
  Serial.print(F(" I="));
  Serial.print(I_CAL, 2);
  Serial.print(F(" F="));
  Serial.println(FASE_CAL, 2);

  lcd.setCursor(0, 0);
  lcd.print("V:");
  lcd.print(vrms, 0);
  lcd.print(" FP:");
  lcd.print(fp, 2);
  lcd.print("  ");

  lcd.setCursor(0, 1);
  lcd.print("A0:");
  lcd.print(a0Min);
  lcd.print("-");
  lcd.print(a0Max);
  lcd.print("   ");

  // Reinicia janela a cada ciclo de print para acompanhar o trimpot
  a0Min = 1023;
  a0Max = 0;
}
