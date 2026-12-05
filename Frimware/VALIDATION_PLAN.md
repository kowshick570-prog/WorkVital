# Validation plan — record real results, do not fabricate

## A. Bench tests
- [ ] Confirm board model, firmware build and library versions.
- [ ] Verify supply voltage/current and sensor I²C detection.
- [ ] Record MAX30102 raw IR with no contact, stable contact and controlled movement.
- [ ] Compare pulse estimates against a suitable reference under a documented protocol.
- [ ] Compare MLX90614 object readings against a suitable reference at defined distance/conditions.
- [ ] Verify motor switching without MCU brownout or sensor corruption.

## B. Software tests
- [x] Included Python unit tests cover threshold baseline behavior with simulated values.
- [ ] Compile firmware for exact board and record compiler/library versions.
- [ ] MQTT publish/subscribe test with authenticated broker.
- [ ] Disconnect network, collect samples, reconnect and verify replay/order/duplicates.
- [ ] Test malformed, missing and out-of-range sensor values.

## C. Human-factor / field tests
Only with appropriate consent, oversight and privacy controls:
- [ ] Document sample size, duration, environment and inclusion criteria.
- [ ] Record false alerts per worker-hour and missed events against an appropriate reference.
- [ ] Assess comfort, fit, skin contact, cleaning and enclosure safety.
- [ ] Test multiple shifts and connectivity conditions.

## D. Battery
Measure current in sensing, Wi-Fi transmit, MQTT reconnect and idle states. Calculate runtime from measured average current and usable battery capacity; then confirm by discharge testing. Do not rely on a theoretical estimate alone.

## Results template
Date | Firmware commit | Board | Test setup | Sample count/duration | Reference method | Result | Issues | Tester
