#include <WiFi.h>
#include <Firebase_ESP_Client.h>
#include <DHT.h>
#include <LiquidCrystal_I2C.h>

// ----- USER CONFIGURATION -----
#define WIFI_SSID "Insertcoin"
#define WIFI_PASSWORD "YOUR_WIFI_PASSWORD"

// Your Firebase Realtime Database URL.
// Example: https://your-project-id-default-rtdb.firebaseio.com/
#define FIREBASE_DATABASE_URL "https://cropguard-iot-default-rtdb.asia-southeast1.firebasedatabase.app/"
#define FIREBASE_API_KEY "YOUR_FIREBASE_API_KEY"

// ----- HARDWARE PINS -----
#define DHT_PIN 4
#define DHT_TYPE DHT11
#define UV_PIN 34
#define BUZZER_PIN 26

#define LCD_ADDRESS 0x27
#define LCD_COLUMNS 16
#define LCD_ROWS 2

// ----- LIBRARY OBJECTS -----
DHT dht(DHT_PIN, DHT_TYPE);
LiquidCrystal_I2C lcd(LCD_ADDRESS, LCD_COLUMNS, LCD_ROWS);

FirebaseData fbdo;
FirebaseAuth auth;
FirebaseConfig config;

bool lastAlertActive = false;
int alertCount = 0;

void connectWiFi() {
  Serial.printf("Connecting to %s", WIFI_SSID);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);

  unsigned long start = millis();
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print('.');
    if (millis() - start > 15000) {
      Serial.println("\nWiFi connection failed, retrying...");
      start = millis();
    }
  }

  Serial.println();
  Serial.print("WiFi connected, IP: ");
  Serial.println(WiFi.localIP());
}

String getUVCategory(float uvIndex) {
  if (uvIndex < 3.0) return "Low";
  if (uvIndex < 6.0) return "Moderate";
  if (uvIndex < 8.0) return "High";
  if (uvIndex < 11.0) return "Very High";
  return "Extreme";
}

String getCropAction(const String &category) {
  if (category == "Low") return "Safe conditions for plants.";
  if (category == "Moderate") return "Use light shade during midday.";
  if (category == "High") return "Move plants into shade soon.";
  if (category == "Very High") return "Protect plants and reduce exposure.";
  return "Keep plants covered and hydrated.";
}

String getHumidStatus(float humidity) {
  if (humidity < 30.0) return "Dry";
  if (humidity < 60.0) return "Normal";
  return "High";
}

String getTempStatus(float temperature) {
  if (temperature < 18.0) return "Cold";
  if (temperature < 25.0) return "Comfortable";
  if (temperature < 30.0) return "Warm";
  return "Hot";
}

float readUVVoltage() {
  int raw = analogRead(UV_PIN);
  float voltage = raw * (3.3 / 4095.0);
  return voltage;
}

float calculateUVIndex(float voltage) {
  // Simple calibration: 0-3.3V maps to roughly 0-16 UV index.
  float uvIndex = voltage * 5.0;
  if (uvIndex < 0) uvIndex = 0;
  return uvIndex;
}

void updateLCD(float uvIndex, float temperature, float humidity) {
  String category = getUVCategory(uvIndex);
  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("UV:");
  lcd.print(uvIndex, 1);
  lcd.print(" ");
  lcd.print(category.substring(0, min(3, category.length())));

  lcd.setCursor(0, 1);
  lcd.print("T:");
  lcd.print(temperature, 1);
  lcd.print("C H:");
  lcd.print(humidity, 1);
  lcd.print("%");
}

void updateBuzzer(bool alertActive) {
  if (alertActive) {
    digitalWrite(BUZZER_PIN, HIGH);
  } else {
    digitalWrite(BUZZER_PIN, LOW);
  }
}

void initializeFirebase() {
  config.database_url = FIREBASE_DATABASE_URL;
  config.api_key = FIREBASE_API_KEY;

  Firebase.begin(&config, &auth);
  Firebase.reconnectWiFi(true);
}

void sendPayload(float uvIndex,
                 float uvVoltage,
                 float temperature,
                 float humidity,
                 const String &uvCategory,
                 const String &cropAction,
                 const String &humidStatus,
                 const String &tempStatus,
                 bool alertActive,
                 int alertCount) {
  FirebaseJson payload;
  payload.set("uvIndex", uvIndex);
  payload.set("uvVoltage", uvVoltage);
  payload.set("temperature", temperature);
  payload.set("humidity", humidity);
  payload.set("uvCategory", uvCategory);
  payload.set("cropAction", cropAction);
  payload.set("humidStatus", humidStatus);
  payload.set("tempStatus", tempStatus);
  payload.set("alertActive", alertActive);
  payload.set("alertCount", alertCount);

  String latestPath = "/cropguard/latest";
  String historyPath = "/cropguard/history/entry_" + String(millis());

  if (Firebase.RTDB.setJSON(&fbdo, latestPath.c_str(), payload)) {
    Serial.println("Updated /cropguard/latest");
  } else {
    Serial.printf("Failed to update latest: %s\n", fbdo.errorReason().c_str());
  }

  if (Firebase.RTDB.setJSON(&fbdo, historyPath.c_str(), payload)) {
    Serial.printf("Added history entry: %s\n", historyPath.c_str());
  } else {
    Serial.printf("Failed to push history: %s\n", fbdo.errorReason().c_str());
  }
}

void setup() {
  Serial.begin(115200);
  pinMode(BUZZER_PIN, OUTPUT);
  digitalWrite(BUZZER_PIN, LOW);

  dht.begin();
  lcd.init();
  lcd.backlight();

  connectWiFi();
  initializeFirebase();
  lcd.clear();
  lcd.print("CropGuard Ready");
  delay(1500);
}

void loop() {
  if (WiFi.status() != WL_CONNECTED) {
    connectWiFi();
  }

  float humidity = dht.readHumidity();
  float temperature = dht.readTemperature();
  float uvVoltage = readUVVoltage();
  float uvIndex = calculateUVIndex(uvVoltage);
  String uvCategory = getUVCategory(uvIndex);
  String cropAction = getCropAction(uvCategory);
  String humidStatus = getHumidStatus(humidity);
  String tempStatus = getTempStatus(temperature);
  bool alertActive = uvIndex >= 6.0;

  if (alertActive && !lastAlertActive) {
    alertCount++;
  }
  lastAlertActive = alertActive;

  updateLCD(uvIndex, temperature, humidity);
  updateBuzzer(alertActive);
  sendPayload(uvIndex, uvVoltage, temperature, humidity, uvCategory, cropAction, humidStatus, tempStatus, alertActive, alertCount);

  delay(15000);
}
