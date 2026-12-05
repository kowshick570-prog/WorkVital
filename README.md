# WORKVITAL — Worker Health Monitoring Prototype

A generated, end-to-end development baseline for an ESP32-based worker monitoring prototype.

## Important status statement
This repository is **generated source code and a testable development baseline**. It has not been compiled against your exact ESP32-C3 board, flashed to your hardware, or physically validated in a factory. The included automated tests validate software logic using simulated inputs only. Do not describe simulated tests as physical prototype test results.

This is a monitoring aid, not a medical device. It must not diagnose disease, determine fitness for duty, or replace medical assessment. MAX30102 readings are sensitive to movement, fit, perfusion and sensor placement. MLX90614 measures surface/object temperature, not core body temperature. Establish signal-quality checks and validate thresholds before any operational use.

## Included modules
- `firmware/` — ESP32 Arduino firmware baseline: MAX30102 pulse-rate signal, MLX90614 object temperature, configurable threshold alerts, vibration output, MQTT publishing and LittleFS offline queue.
- `backend/` — MQTT message contract, Firebase security-rules template and deployment notes.
- `dashboard/` — Flutter starter dashboard with MQTT subscription and live readings.
- `ml/` — Python anomaly scoring baseline, dataset schema and unit tests.
- `tests/` — Python tests for alert logic and anomaly scoring.
- `docs/` — architecture, wiring assumptions, build steps, validation plan and limitations.

## Hardware assumptions to verify
- ESP32-C3 Mini board (GPIO mapping differs across board variants)
- MAX30102 breakout
- MLX90614 breakout
- Vibration motor switched by a transistor/MOSFET driver (never directly from GPIO)
- Protected 18650 cell and suitable charging/power regulation
- Wi-Fi access and an MQTT broker

The generated firmware uses GPIO 8/9 as example I²C pins and GPIO 3 for vibration. Change these after checking your exact board pinout. Check sensor breakout supply voltage and logic levels before connecting.

## Build order
1. Read `docs/HARDWARE_AND_WIRING.md`.
2. Install Arduino IDE, ESP32 board support and libraries listed in `firmware/README.md`.
3. Copy `firmware/config.example.h` to `firmware/config.h`, then enter local Wi-Fi/MQTT settings. `config.h` is ignored by Git.
4. Open `firmware/WORKVITAL.ino`, select the exact ESP32-C3 board and compile.
5. Test sensors over Serial before enabling network publishing.
6. Run the Python tests: `python -m unittest discover -s tests -v`.
7. Follow `docs/VALIDATION_PLAN.md` for bench and supervised prototype tests.
8. Configure and secure backend/dashboard before handling identifiable worker data.

## MQTT contract
Topic: `workvital/devices/<device_id>/telemetry`

Payload:
```json
{
  "device_id": "wv-001",
  "timestamp_ms": 123456789,
  "heart_rate_bpm": 76.0,
  "ir_raw": 85000,
  "object_temp_c": 33.2,
  "signal_quality": "GOOD",
  "alert": false,
  "alert_reason": "",
  "source": "live"
}
```
Offline replay uses `"source":"offline"` and includes `queued_at_ms`.

## What is not yet production-complete
- No clinically validated SpO₂ or arrhythmia algorithm is included.
- WhatsApp notification integration is not implemented; use an approved provider/server-side integration only, never embed provider secrets in firmware.
- Firebase ingestion from MQTT requires a trusted backend/Cloud Function or server process; the device should not write directly using privileged credentials.
- MQTT TLS certificate validation and broker authentication must be configured for deployment.
- LittleFS queue is bounded and best-effort; power loss during writes and flash wear require further validation.
- The Flutter screen is a functional starter, not a complete worker identity/shift administration system.
- Battery runtime, sensor accuracy, false-alarm rate and field reliability require physical measurement.

## License
No license selected. Add a license only after deciding how the project may be reused.
