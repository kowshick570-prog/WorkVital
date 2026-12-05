# Hardware and wiring assumptions

## I²C sensors
Both MAX30102 and MLX90614 can share one I²C bus if addresses do not conflict:
- ESP32 SDA → both sensor SDA
- ESP32 SCL → both sensor SCL
- Common ground
- Regulated supply compatible with each breakout board

Check breakout specifications. Some modules accept 5V at VIN but use 3.3V logic; others do not. Never assume.

## Vibration output
ESP32 GPIO → resistor → transistor/MOSFET control terminal. Motor current comes from a suitable supply, not the GPIO. Add a flyback diode for an inductive motor where appropriate. Share ground. Validate transistor pinout; 2N2222 pin arrangements vary by package/manufacturer.

## Battery
Use a protected 18650 cell, suitable charger/protection and regulator/power-path design. Verify thermal behavior and charging safety. Do not wire a bare cell directly to a board unless the board explicitly includes the required power management.

## Pin warning
The generated example uses SDA=8, SCL=9, vibration=3. These are placeholders only. Check your exact ESP32-C3 Mini board schematic and avoid boot-strapping, USB/JTAG or reserved pins as applicable.
