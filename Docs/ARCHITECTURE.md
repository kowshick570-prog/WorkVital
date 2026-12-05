# System architecture

```text
MAX30102 ─┐
          ├─ I²C ─ ESP32-C3 ─ vibration driver → motor
MLX90614 ─┘               │
                          ├─ LittleFS queue when offline
                          └─ Wi-Fi → MQTT broker → trusted backend
                                               └─ Firebase / Flutter dashboard
```

## Data path
1. Sensors are sampled by the MCU.
2. Signal-quality status gates whether a pulse estimate is considered usable.
3. Configured prototype thresholds create a local alert.
4. A JSON telemetry message is sent to MQTT.
5. When offline, messages are appended to a bounded LittleFS queue and replayed after reconnection.
6. A trusted server-side subscriber should validate and store messages for the app.

## Known limitations
- The example firmware does not compute SpO₂.
- Object temperature is not core body temperature.
- The sample dashboard uses a public MQTT test broker for demonstration only.
- Production requires authenticated TLS, tenant-aware access control and backend validation.
