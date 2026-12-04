/*
 * Controlador Automático de Fator de Potência
 * Arduino Uno + ZMPT101B (A0) + ACS712 (A1) + LCD I2C + banco binário 5 estágios
 *
 * Bibliotecas: EmonLib, LiquidCrystal_I2C
 * Relés: lógica invertida (LOW = ligado)
 *
 * Ajuste V_CAL, I_CAL e FASE_CAL após o procedimento em docs/CALIBRACAO.md
 */

#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include "EmonLib.h"

// LCD 16x2 — troque para 0x3F se 0x27 não funcionar
LiquidCrystal_I2C lcd(0x27, 16, 2);
EnergyMonitor emon1;

const int PINO_TENSAO = A0;
const int PINO_CORRENTE = A1;

// Constantes de calibração (ajustar na bancada)
float V_CAL = 234.26;   // multímetro
float FASE_CAL = 1.70;  // carga resistiva até FP ≈ 1.00
float I_CAL = 15.15;    // alicate amperímetro (ACS712-20A típico)

const int NUM_ESTAGIOS = 5;
const int pinosRele[NUM_ESTAGIOS] = {4, 5, 6, 7, 8};
const int valorCap_uF[NUM_ESTAGIOS] = {1, 2, 4, 8, 15}; // total = 30 uF
const int CAP_MAX_uF = 30;

const float FP_MINIMO = 0.92;  // limite ANEEL
const float FP_ALVO = 0.95;    // alvo após correção
const float FP_MAX_CAP = 0.98; // evita sobrecompensação capacitiva
const float FREQ_REDE = 60.0;
const unsigned long INTERVALO_CONTROLE = 3000; // ms entre manobras

// true = chaveia capacitores; false = só mede (modo calibração embutido)
const bool CONTROLE_AUTOMATICO = true;

int capAtual_uF = 0;
unsigned long ultimoAjuste = 0;

void acionarBanco(int capDesejado_uF) {
  if (capDesejado_uF < 0) capDesejado_uF = 0;
  if (capDesejado_uF > CAP_MAX_uF) capDesejado_uF = CAP_MAX_uF;
  capAtual_uF = capDesejado_uF;

  int restante = capAtual_uF;
  // Guloso: maior → menor (15, 8, 4, 2, 1)
  for (int i = NUM_ESTAGIOS - 1; i >= 0; i--) {
    if (restante >= valorCap_uF[i]) {
      digitalWrite(pinosRele[i], LOW);  // liga
      restante -= valorCap_uF[i];
    } else {
      digitalWrite(pinosRele[i], HIGH); // desliga
    }
  }
}

void atualizarLCD(float vrms, float irms, float p, float fp) {
  lcd.setCursor(0, 0);
  lcd.print("V:");
  lcd.print(vrms, 0);
  lcd.print(" I:");
  lcd.print(irms, 2);
  lcd.print("A   ");

  lcd.setCursor(0, 1);
  lcd.print("FP:");
  lcd.print(fp, 2);
  lcd.print(" C:");
  lcd.print(capAtual_uF);
  lcd.print("uF  ");

  // Potência ativa ocasionalmente no Serial (LCD 16x2 limitado)
  (void)p;
}

void setup() {
  Serial.begin(9600);

  lcd.init();
  lcd.backlight();
  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("Controlador FP");
  lcd.setCursor(0, 1);
  lcd.print("Iniciando...");

  for (int i = 0; i < NUM_ESTAGIOS; i++) {
    pinMode(pinosRele[i], OUTPUT);
    digitalWrite(pinosRele[i], HIGH); // desligado (lógica invertida)
  }
  capAtual_uF = 0;

  emon1.voltage(PINO_TENSAO, V_CAL, FASE_CAL);
  emon1.current(PINO_CORRENTE, I_CAL);

  delay(1500);
  lcd.clear();
  ultimoAjuste = millis();
}

void loop() {
  // ~20 semiciclos a 60 Hz (EmonLib)
  emon1.calcVI(20, 2000);

  float vrms = emon1.Vrms;
  float irms = emon1.Irms;
  float p = emon1.realPower;
  float s = emon1.apparentPower;
  float fp = emon1.powerFactor;

  // Proteções numéricas
  if (isnan(fp) || isinf(fp) || s < 1.0) {
    fp = 1.0;
  }
  if (fp > 1.0) fp = 1.0;
  if (fp < 0.0) fp = 0.0;

  atualizarLCD(vrms, irms, p, fp);

  Serial.print("V=");
  Serial.print(vrms, 1);
  Serial.print(" I=");
  Serial.print(irms, 3);
  Serial.print(" P=");
  Serial.print(p, 1);
  Serial.print(" S=");
  Serial.print(s, 1);
  Serial.print(" FP=");
  Serial.print(fp, 3);
  Serial.print(" C=");
  Serial.print(capAtual_uF);
  Serial.println("uF");

  if (!CONTROLE_AUTOMATICO) {
    delay(200);
    return;
  }

  unsigned long agora = millis();
  if (agora - ultimoAjuste < INTERVALO_CONTROLE) {
    return;
  }

  // Sobrecompensação: reduzir banco
  if (fp > FP_MAX_CAP && capAtual_uF > 0) {
    int novo = capAtual_uF - 1;
    if (novo < 0) novo = 0;
    acionarBanco(novo);
    ultimoAjuste = agora;
    return;
  }

  // Correção indutiva: FP abaixo do mínimo ANEEL
  if (fp < FP_MINIMO && p > 5.0 && vrms > 50.0) {
    float fp1 = fp;
    if (fp1 < 0.05) fp1 = 0.05; // evita acos/tan extremos

    float qc = p * (tan(acos(fp1)) - tan(acos(FP_ALVO)));
    if (qc < 0) qc = 0;

    float denom = 2.0 * PI * FREQ_REDE * vrms * vrms;
    float creq_uF = 0;
    if (denom > 0) {
      creq_uF = (qc / denom) * 1e6;
    }

    // Sensores a montante: soma capacitância já conectada
    int alvo = (int)(capAtual_uF + creq_uF + 0.5);
    if (alvo > CAP_MAX_uF) alvo = CAP_MAX_uF;
    if (alvo < 0) alvo = 0;

    if (alvo != capAtual_uF) {
      acionarBanco(alvo);
      ultimoAjuste = agora;
      Serial.print("Ajuste Qc=");
      Serial.print(qc, 1);
      Serial.print(" VAr -> C=");
      Serial.print(alvo);
      Serial.println("uF");
    } else {
      ultimoAjuste = agora;
    }
    return;
  }

  // FP bom e acima do alvo com banco ligado: pode reduzir 1 uF
  if (fp >= FP_ALVO && capAtual_uF > 0 && fp < FP_MAX_CAP) {
    // mantém; não oscilar
    ultimoAjuste = agora;
  }
}
