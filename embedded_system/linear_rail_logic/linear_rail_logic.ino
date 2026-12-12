#include <WiFi.h>
#include <WebServer.h>
#include <Preferences.h>
#include <cmath>
#include <ArduinoJson.h>
#include "secrets.h"

Preferences preferences;

WebServer server(80);

int currPos = 1;

// stepper motor connections for linear rail
const int STEP = 25;
const int DIR = 26;
const int EN = 27;

// stepper motor connections for game retrieval
const int IN1 = 16;
const int IN2 = 17;
const int IN3 = 18;
const int IN4 = 19;

const int stepSequence[8][4] = {
  {1, 0, 0, 0},
  {1, 1, 0, 0},
  {0, 1, 0, 0},
  {0, 1, 1, 0},
  {0, 0, 1, 0},
  {0, 0, 1, 1},
  {0, 0, 0, 1},
  {1, 0, 0, 1}
};

int currentStep = 0;

void setup() {
  Serial.begin(115200);
  delay(1000);

  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.print("Connecting to WiFi...");

  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }

  Serial.print("\nConnected to WiFi.");
  Serial.print("\nIP Address: "); 
  Serial.print(WiFi.localIP());

  pinMode(STEP, OUTPUT);
  pinMode(DIR, OUTPUT);
  pinMode(EN, OUTPUT);

  digitalWrite(EN, LOW);

  pinMode(IN1, OUTPUT);
  pinMode(IN2, OUTPUT);
  pinMode(IN3, OUTPUT);
  pinMode(IN4, OUTPUT);

  Serial.print("\nStepper motors initialized.");

  preferences.begin("linear_rail", false);

  currPos = preferences.getInt("position", 1);

  Serial.print("\nInitial Position: ");
  Serial.print(currPos);

  server.on("/retrieve", HTTP_POST, handleRetrieveGame);
  server.on("/retrieve", HTTP_OPTIONS, handleOptions);

  server.begin();
}

void stepMotor(int direction) {
  currentStep += direction;

  if (currentStep > 7) currentStep = 0;
  if (currentStep < 0) currentStep = 7;

  digitalWrite(IN1, stepSequence[currentStep][0]);
  digitalWrite(IN2, stepSequence[currentStep][1]);
  digitalWrite(IN3, stepSequence[currentStep][2]);
  digitalWrite(IN4, stepSequence[currentStep][3]);

  delay(2);
}

void rotateMotor(int steps, int direction) {
  for (int i = 0; i < steps; i++) {
    stepMotor(direction);
  }
}

void setRotationDirection(int gamePos) {
  if (gamePos > currPos) {
    digitalWrite(DIR, HIGH);
    delayMicroseconds(1000);
  }
  else {
    digitalWrite(DIR, LOW);
    delayMicroseconds(1000);
  }
}

void moveRail(int gamePos) {
  const int distance = std::abs(gamePos - currPos);
  const int steps = distance * 500;

  if (distance == 0) return;

  setRotationDirection(gamePos);

  Serial.print("\nSteps: ");
  Serial.print(steps);

  for (int i = 0; i < steps; i++) {
    digitalWrite(STEP, HIGH);
    delayMicroseconds(1000);

    digitalWrite(STEP, LOW);
    delayMicroseconds(1000);
  }

  currPos = gamePos;

  preferences.putInt("position", currPos);

  Serial.print("\nUpdated Position: ");
  Serial.print(currPos);
}

void pushGame() {
  rotateMotor(1500, 1);
  delay(500);
  rotateMotor(1500, -1);
  delay(500);
}

void handleRetrieveGame() {
  if (!server.hasArg("plain")) {
    server.send(400, "application/json", "{\"error\":\"Missing JSON body\"}");
    return;
  }

  String body = server.arg("plain");
  JsonDocument doc;
  DeserializationError error = deserializeJson(doc, body);

  if (error) {
    server.send(400, "application/json", "{\"error\":\"Invalid JSON\"}");
    return;
  }

  if (!doc["game_position"].is<int>()) {
    server.send(400, "application/json", "{\"error\":\"Missing or invalid game position type\"}");
    return; 
  }

  int gamePos = doc["game_position"];

  if (gamePos < 1 || gamePos > 30) {
    server.send(400, "application/json", "{\"error\":\"Invalid game position\"}");
    return;
  }

  moveRail(gamePos);
  pushGame();

  server.sendHeader("Access-Control-Allow-Origin", "*");
  server.send(200, "application/json", "{\"success\":true}");
}

void handleOptions() {
  server.sendHeader("Access-Control-Allow-Origin", "*");
  server.sendHeader("Access-Control-Allow-Methods", "POST");
  server.sendHeader("Access-Control-Allow-Headers", "Content-Type");
  server.send(204);
}

void loop() {
  server.handleClient();
}