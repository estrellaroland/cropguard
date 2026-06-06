# CropGuard

CropGuard is a Flutter dashboard for UV, temperature, and humidity monitoring backed by Firebase.

## What this app does

- Displays live telemetry from `/cropguard/latest`
- Shows the last several entries from `/cropguard/history`
- Filters active UV alerts
- Supports a demo fallback when Firebase is not configured

## Hardware setup

This app is designed to work with an ESP32-based IoT sensor system:

- **ESP32** — main controller and WiFi gateway
- **GUVA-S12SD** — UV sensor
- **DHT11** — temperature and humidity sensor
- **16x2 LCD with I2C backpack** — local display
- **Active buzzer** — UV alert warning

## Firebase requirements

To use real sensor data, add Firebase configuration to your project:

1. Create a Firebase project
2. Enable Realtime Database
3. Add `google-services.json` to `android/app`
4. Add `GoogleService-Info.plist` to `ios/Runner`

> Web requires additional Firebase web configuration. If web is used without Firebase setup, the app runs in demo mode.

## Expected Realtime Database structure

### `/cropguard/latest`

A single object with the most recent values, for example:

```json
{
  "uvIndex": 8.2,
  "uvVoltage": 2.7,
  "temperature": 31.4,
  "humidity": 64.2,
  "uvCategory": "High",
  "cropAction": "Move plants to shade and mist leaves.",
  "humidStatus": "Slightly humid",
  "tempStatus": "Warm",
  "alertActive": true,
  "alertCount": 2
}
```

### `/cropguard/history`

A map of timestamped entries, for example:

```json
{
  "entry1": {
    "uvIndex": 8.2,
    "uvVoltage": 2.7,
    "temperature": 31.4,
    "humidity": 64.2,
    "uvCategory": "High",
    "cropAction": "Move plants to shade and mist leaves.",
    "humidStatus": "Slightly humid",
    "tempStatus": "Warm",
    "alertActive": true,
    "alertCount": 2
  },
  "entry2": {
    "uvIndex": 6.5,
    "uvVoltage": 2.1,
    "temperature": 29.0,
    "humidity": 58.5,
    "uvCategory": "Moderate",
    "cropAction": "Normal care, monitor moisture.",
    "humidStatus": "Normal",
    "tempStatus": "Warm",
    "alertActive": false,
    "alertCount": 1
  }
}
```

## Running the app

Use these commands to run locally:

```bash
flutter pub get
flutter run -d chrome
```

For full native Firebase support, run on Android or iOS with the appropriate config files.

## Arduino ESP32 setup

The `esp32_cropguard.ino` sketch is included in this repository for Arduino IDE users.

### Required libraries

Install these Arduino libraries using Library Manager before uploading:

- `Firebase ESP32 Client` by Mobizt
- `ArduinoJson` by Benoit Blanchon
- `DHT sensor library` by Adafruit
- `LiquidCrystal I2C` by Frank de Brabander

### Upload steps

1. Open `esp32_cropguard.ino` in Arduino IDE.
2. Set your ESP32 board and COM port.
3. Replace the placeholders in the sketch:
   - `WIFI_SSID`
   - `WIFI_PASSWORD`
   - `FIREBASE_DATABASE_URL`
   - `FIREBASE_API_KEY`
4. Upload to the ESP32.
5. Open Serial Monitor at `115200` baud to confirm the connection and Firebase updates.

### Notes for the ESP32 sketch

- The sketch reads the DHT11, GUVA-S12SD, and writes results to `/cropguard/latest`.
- It also appends entries to `/cropguard/history` every 15 seconds.
- The buzzer will sound when UV is above the alert threshold.
- The LCD displays current UV, temperature, and humidity.

## Notes

- The app now supports fallback demo data when Firebase is unavailable.
- For real-time IoT telemetry, the ESP32 must push the correct JSON payload to Firebase.
