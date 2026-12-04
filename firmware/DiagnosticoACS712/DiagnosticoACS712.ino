/*
 * Diagnóstico do ACS712 — mostra o sinal bruto em A1.
 * Não precisa de biblioteca.
 *
 * Ligação: ACS712 VCC → 5V | GND → GND | OUT → A1
 * Monitor Serial: 9600
 *
 * Valores esperados (ACS712 ligado corretamente):
 *   Sem carga:  media ~512, pico-a-pico < 10
 *   Lâmpada 60-100 W: pico-a-pico cresce um pouco (10 a 40)
 *
 * Sinais de problema:
 *   media ~0 ou ~1023    → OUT em curto com GND/5V ou sensor sem alimentação
 *   pico-a-pico > 300    → A1 solto (fio OUT não encosta em A1) ou GND faltando
 *   media muda muito     → mau contato no jumper
 */

const int PINO = A1;
const int AMOSTRAS = 1000;

void setup() {
  Serial.begin(9600);
  Serial.println(F("=== Diagnostico ACS712 em A1 ==="));
  Serial.println(F("min  max  media  pico-a-pico"));
}

void loop() {
  int vmin = 1023;
  int vmax = 0;
  long soma = 0;

  for (int i = 0; i < AMOSTRAS; i++) {
    int v = analogRead(PINO);
    if (v < vmin) vmin = v;
    if (v > vmax) vmax = v;
    soma += v;
  }

  float media = (float)soma / AMOSTRAS;
  int pp = vmax - vmin;

  Serial.print(vmin);
  Serial.print(F("  "));
  Serial.print(vmax);
  Serial.print(F("  "));
  Serial.print(media, 1);
  Serial.print(F("  "));
  Serial.print(pp);

  if (media < 50 || media > 970) {
    Serial.print(F("   <- media errada: confira VCC/GND do sensor"));
  } else if (pp > 300) {
    Serial.print(F("   <- ruido enorme: OUT solto de A1 ou GND faltando"));
  }
  Serial.println();

  delay(500);
}
