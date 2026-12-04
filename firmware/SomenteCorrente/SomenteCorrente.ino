/*
 * Medição somente com ACS712 (sem ZMPT101B)
 * Não usa offsetI da EmonLib (privado em algumas versões).
 *
 * Ligações:
 *   ACS712 VCC → 5V | GND → GND | OUT → A1
 *   Fase da carga em série nos bornes de potência (IP+/IP-)
 *   LCD I2C: VCC→5V GND→GND SDA→A4 SCL→A5
 *
 * 1) Ajuste ACS712_MODELO (5, 20 ou 30).
 * 2) Upload com a LÂMPADA DESLIGADA (calibra o zero).
 *
 * Biblioteca: LiquidCrystal_I2C (aviso de AVR pode ser ignorado)
 */

#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include <math.h>

// ====== AJUSTE AQUI ======
const int ACS712_MODELO = 20;   // 5, 20 ou 30
const float RUIDO_MAX_A = 0.15; // abaixo disso = 0 A
const bool USAR_LCD = true;
const float VCC = 5.0;
// =========================

const int PINO_CORRENTE = A1;
const int pinosRele[] = {4, 5, 6, 7, 8};

float sensibilidade_V_por_A = 0.100; // 20A padrão
float offsetADC = 512.0;             // zero calibrado no setup
uint8_t lcdAddr = 0;
bool lcdOk = false;
LiquidCrystal_I2C lcd(0x27, 16, 2);

float sensibilidadeDoModelo(int modelo) {
  if (modelo == 5) return 0.185;   // V/A
  if (modelo == 30) return 0.066;
  return 0.100;                    // 20A
}

float mediaA1(int n) {
  long soma = 0;
  for (int i = 0; i < n; i++) {
    soma += analogRead(PINO_CORRENTE);
    delay(2);
  }
  return (float)soma / n;
}

// RMS da corrente em ampères (amostras em ~1 ciclo @ 60 Hz)
float medirIrms(int amostras) {
  double somaQuad = 0;
  for (int i = 0; i < amostras; i++) {
    float adc = analogRead(PINO_CORRENTE);
    float volts = (adc - offsetADC) * (VCC / 1023.0);
    float amp = volts / sensibilidade_V_por_A;
    somaQuad += (double)amp * amp;
  }
  return sqrt(somaQuad / amostras);
}

uint8_t detectarLCD() {
  Serial.println(F("Buscando LCD I2C em A4/A5..."));
  for (uint8_t addr = 1; addr < 127; addr++) {
    Wire.beginTransmission(addr);
    if (Wire.endTransmission() == 0) {
      Serial.print(F("  I2C encontrado: 0x"));
      if (addr < 16) Serial.print('0');
      Serial.println(addr, HEX);
      if (addr == 0x27 || addr == 0x3F || addr == 0x20 || addr == 0x38) {
        return addr;
      }
    }
  }
  return 0;
}

void setup() {
  Serial.begin(9600);
  Wire.begin();

  for (int i = 0; i < 5; i++) {
    pinMode(pinosRele[i], OUTPUT);
    digitalWrite(pinosRele[i], HIGH);
  }

  sensibilidade_V_por_A = sensibilidadeDoModelo(ACS712_MODELO);

  Serial.println(F("=== Somente corrente (ACS712 em A1) ==="));
  Serial.print(F("Modelo ACS712-"));
  Serial.print(ACS712_MODELO);
  Serial.print(F("A | sens="));
  Serial.print(sensibilidade_V_por_A * 1000.0, 0);
  Serial.println(F(" mV/A"));
  Serial.println(F("Deixe a LAMPADA DESLIGADA nos proximos 2s (zero)..."));
  delay(2000);

  offsetADC = mediaA1(400);
  Serial.print(F("Offset A1 (zero) = "));
  Serial.print(offsetADC, 1);
  Serial.println(F("  (ideal ~512)"));
  if (offsetADC < 400 || offsetADC > 600) {
    Serial.println(F("AVISO: offset longe de 512. Confira VCC/GND/OUT do ACS712."));
  }

  if (USAR_LCD) {
    lcdAddr = detectarLCD();
    if (lcdAddr == 0) {
      // Tenta endereços comuns mesmo se o scan falhar
      Serial.println(F("Scan vazio — tentando 0x27 e 0x3F..."));
      lcdAddr = 0x27;
    }
    lcd = LiquidCrystal_I2C(lcdAddr, 16, 2);
    lcd.init();
    lcd.begin(16, 2);
    lcd.backlight();
    lcd.clear();
    lcd.setCursor(0, 0);
    lcd.print("ACS712 OK");
    lcd.setCursor(0, 1);
    lcd.print("I2C 0x");
    lcd.print(lcdAddr, HEX);
    lcdOk = true;
    delay(1500);
    lcd.clear();
    Serial.println(F("Se o LCD esta branco/preto: GIRE o trimpot azul do modulo I2C (contraste)."));
    Serial.println(F("Fios: VCC=5V GND SDA=A4 SCL=A5"));
  }

  Serial.println(F("Pronto. Ligue a lampada para ver Irms."));
}

void loop() {
  float irms = medirIrms(1000);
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
    lcd.print((int)offsetADC);
    lcd.print("   ");
  }

  delay(400);
}
