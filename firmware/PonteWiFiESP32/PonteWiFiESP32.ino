/*
 * Ponte Wi-Fi ESP32 para o Controlador Automático de Fator de Potência
 *
 * Papel do ESP32: APENAS ponte de comunicação Wi-Fi (SoftAP + HTTP REST/JSON).
 * Toda a medição AC (ZMPT101B / ACS712) e acionamento dos relés permanecem no Arduino Uno.
 *
 * Ligação física Uno <-> ESP32 (veja docs/PINAGEM_ESP32.md):
 *   Uno D3 (TX, 5 V) --[divisor 1k + 2k -> 3,3 V]--> ESP32 GPIO16 (RX2)
 *   Uno D2 (RX)      <------------------------------ ESP32 GPIO17 (TX2)
 *   GND comum entre Uno, ESP32 e fonte 5 V / 2 A (ESP32 alimentado no pino VIN/5V).
 *
 * Bibliotecas: apenas core oficial do ESP32 (WiFi.h, WebServer.h).
 */

#include <WiFi.h>
#include <WebServer.h>

// Rede Wi-Fi própria (SoftAP) — não depende de roteador na bancada/apresentação
const char* AP_SSID = "ControladorFP-UFMT";
const char* AP_PASS = "12345678"; // mínimo 8 caracteres

// UART2 dedicada para o Arduino Uno
constexpr int UNO_RX_PIN = 16; // recebe do TX (D3) do Uno via divisor resistivo
constexpr int UNO_TX_PIN = 17; // envia para RX (D2) do Uno
constexpr unsigned long UNO_BAUD = 9600;
constexpr unsigned long OFFLINE_TIMEOUT_MS = 5000;

WebServer server(80);

struct Telemetria {
  float v = 0.0f;
  float i = 0.0f;
  float p = 0.0f;
  float s = 0.0f;
  float fp = 1.0f;
  int cap_uf = 0;
  bool modoAuto = true;
  float v_cal = 234.26f;
  float i_cal = 15.15f;
  float fase_cal = 1.70f;
  unsigned long ultimaAtualizacaoMs = 0;
  bool recebeuFrame = false;
};

Telemetria estado;
String bufferSerial;

const int ESTAGIOS_UF[5] = {1, 2, 4, 8, 15};

void enviarHeadersCors() {
  server.sendHeader("Access-Control-Allow-Origin", "*");
  server.sendHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
  server.sendHeader("Access-Control-Allow-Headers", "Content-Type");
}

void processarFrameUno(const String& linha) {
  // Formato esperado: $V,I,P,S,FP,C,AUTO,V_CAL,I_CAL,FASE_CAL
  if (!linha.startsWith("$")) return;

  String corpo = linha.substring(1);
  float vals[10];
  int idx = 0;
  int inicio = 0;

  while (idx < 10) {
    int virgula = corpo.indexOf(',', inicio);
    String token = (virgula == -1) ? corpo.substring(inicio) : corpo.substring(inicio, virgula);
    token.trim();
    if (token.length() == 0) return;
    vals[idx++] = token.toFloat();
    if (virgula == -1) break;
    inicio = virgula + 1;
  }

  // Aceita 7 campos (básico) ou 10 campos (com calibração)
  if (idx < 7) return;

  estado.v = vals[0];
  estado.i = vals[1];
  estado.p = vals[2];
  estado.s = vals[3];
  estado.fp = vals[4];
  estado.cap_uf = (int)(vals[5] + 0.5f);
  estado.modoAuto = ((int)(vals[6] + 0.5f)) != 0;

  if (idx >= 10) {
    estado.v_cal = vals[7];
    estado.i_cal = vals[8];
    estado.fase_cal = vals[9];
  }

  estado.ultimaAtualizacaoMs = millis();
  estado.recebeuFrame = true;
}

void lerSerialUno() {
  while (Serial2.available() > 0) {
    char c = (char)Serial2.read();
    if (c == '\r') continue;
    if (c == '\n') {
      bufferSerial.trim();
      if (bufferSerial.length() > 0) {
        processarFrameUno(bufferSerial);
      }
      bufferSerial = "";
    } else if (bufferSerial.length() < 120) {
      bufferSerial += c;
    } else {
      bufferSerial = "";
    }
  }
}

void calcularEstagiosAtivos(int cap_uf, bool ativo[5]) {
  int restante = cap_uf;
  if (restante < 0) restante = 0;
  if (restante > 30) restante = 30;
  for (int i = 4; i >= 0; i--) {
    if (restante >= ESTAGIOS_UF[i]) {
      ativo[i] = true;
      restante -= ESTAGIOS_UF[i];
    } else {
      ativo[i] = false;
    }
  }
}

// Extrator simples de campo numérico/booleano de JSON ou form-urlencoded sem depender de ArduinoJson
bool extrairValor(const String& body, const String& chave, String& out) {
  if (server.hasArg(chave)) {
    out = server.arg(chave);
    out.trim();
    return true;
  }

  String padrao = "\"" + chave + "\"";
  int pos = body.indexOf(padrao);
  if (pos < 0) return false;
  int doisPontos = body.indexOf(':', pos + padrao.length());
  if (doisPontos < 0) return false;

  int i = doisPontos + 1;
  while (i < (int)body.length() && (body[i] == ' ' || body[i] == '\t' || body[i] == '"')) {
    i++;
  }
  int fim = i;
  while (fim < (int)body.length() && body[fim] != ',' && body[fim] != '}' && body[fim] != '"' && body[fim] != ' ') {
    fim++;
  }
  if (fim <= i) return false;
  out = body.substring(i, fim);
  out.trim();
  return true;
}

void handleOptions() {
  enviarHeadersCors();
  server.send(204);
}

void handleStatus() {
  enviarHeadersCors();
  unsigned long agora = millis();
  unsigned long idade = estado.recebeuFrame ? (agora - estado.ultimaAtualizacaoMs) : 0;
  bool online = estado.recebeuFrame && (idade <= OFFLINE_TIMEOUT_MS);

  bool estagios[5];
  calcularEstagiosAtivos(estado.cap_uf, estagios);

  String json = "{";
  json += "\"v\":" + String(estado.v, 1) + ",";
  json += "\"i\":" + String(estado.i, 3) + ",";
  json += "\"p\":" + String(estado.p, 1) + ",";
  json += "\"s\":" + String(estado.s, 1) + ",";
  json += "\"fp\":" + String(estado.fp, 3) + ",";
  json += "\"cap_uf\":" + String(estado.cap_uf) + ",";
  json += "\"estagios\":[";
  for (int i = 0; i < 5; i++) {
    json += estagios[i] ? "true" : "false";
    if (i < 4) json += ",";
  }
  json += "],";
  json += "\"auto\":" + String(estado.modoAuto ? "true" : "false") + ",";
  json += "\"v_cal\":" + String(estado.v_cal, 2) + ",";
  json += "\"i_cal\":" + String(estado.i_cal, 2) + ",";
  json += "\"fase_cal\":" + String(estado.fase_cal, 2) + ",";
  json += "\"uno_online\":" + String(online ? "true" : "false") + ",";
  json += "\"age_ms\":" + String(idade);
  json += "}";

  server.send(200, "application/json", json);
}

void handleMode() {
  enviarHeadersCors();
  String body = server.arg("plain");
  String val;
  if (!extrairValor(body, "auto", val)) {
    server.send(400, "application/json", "{\"error\":\"campo 'auto' obrigatorio\"}");
    return;
  }

  bool ligarAuto = (val == "true" || val == "1");
  Serial2.println(ligarAuto ? "MODE:AUTO" : "MODE:MAN");
  estado.modoAuto = ligarAuto;
  server.send(200, "application/json", String("{\"ok\":true,\"auto\":") + (ligarAuto ? "true" : "false") + "}");
}

void handleCap() {
  enviarHeadersCors();
  String body = server.arg("plain");
  String val;
  if (!extrairValor(body, "cap_uf", val)) {
    server.send(400, "application/json", "{\"error\":\"campo 'cap_uf' obrigatorio\"}");
    return;
  }

  int cap = val.toInt();
  if (cap < 0) cap = 0;
  if (cap > 30) cap = 30;
  Serial2.print("CAP:");
  Serial2.println(cap);
  server.send(200, "application/json", String("{\"ok\":true,\"cap_uf\":") + cap + "}");
}

void handleCal() {
  enviarHeadersCors();
  String body = server.arg("plain");
  String vStr, iStr, fStr;
  if (!extrairValor(body, "v_cal", vStr) || !extrairValor(body, "i_cal", iStr) || !extrairValor(body, "fase_cal", fStr)) {
    server.send(400, "application/json", "{\"error\":\"informe v_cal, i_cal e fase_cal\"}");
    return;
  }

  float vCal = vStr.toFloat();
  float iCal = iStr.toFloat();
  float fCal = fStr.toFloat();
  if (vCal <= 0.0f || iCal <= 0.0f) {
    server.send(400, "application/json", "{\"error\":\"v_cal e i_cal devem ser > 0\"}");
    return;
  }

  Serial2.print("CAL:");
  Serial2.print(vCal, 2);
  Serial2.print(",");
  Serial2.print(iCal, 2);
  Serial2.print(",");
  Serial2.println(fCal, 2);

  server.send(200, "application/json", "{\"ok\":true}");
}

void setup() {
  Serial.begin(115200);
  Serial2.begin(UNO_BAUD, SERIAL_8N1, UNO_RX_PIN, UNO_TX_PIN);

  WiFi.mode(WIFI_AP);
  WiFi.softAP(AP_SSID, AP_PASS);

  Serial.println("Ponte Wi-Fi ESP32 iniciada");
  Serial.print("SSID: ");
  Serial.println(AP_SSID);
  Serial.print("IP AP: ");
  Serial.println(WiFi.softAPIP()); // padrão 192.168.4.1

  server.on("/api/status", HTTP_GET, handleStatus);
  server.on("/api/mode", HTTP_POST, handleMode);
  server.on("/api/cap", HTTP_POST, handleCap);
  server.on("/api/cal", HTTP_POST, handleCal);

  server.on("/api/status", HTTP_OPTIONS, handleOptions);
  server.on("/api/mode", HTTP_OPTIONS, handleOptions);
  server.on("/api/cap", HTTP_OPTIONS, handleOptions);
  server.on("/api/cal", HTTP_OPTIONS, handleOptions);

  server.begin();
}

void loop() {
  lerSerialUno();
  server.handleClient();
}
