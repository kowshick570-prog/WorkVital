# Backend integration

The ESP32 publishes JSON telemetry to MQTT:
`workvital/devices/{device_id}/telemetry`

Recommended secure architecture:
1. Device authenticates to an MQTT broker using a unique per-device credential.
2. Broker uses TLS (8883) and ACLs so each device can publish only to its own topic.
3. A trusted backend subscriber validates payloads and writes to Firebase/Firestore.
4. Flutter users authenticate with Firebase Auth and receive only authorized worker/site data.

Do not put Firebase Admin SDK credentials, service-account JSON, WhatsApp tokens or privileged keys in ESP32 firmware or Flutter assets.

The included `firestore.rules` is a deny-by-default starting point, not a complete authorization model. Adapt it to your verified collection structure and test with Firebase Emulator before deployment.
