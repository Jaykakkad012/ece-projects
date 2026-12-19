# Heart rate monitor on 8051

Counts heartbeats with an AT89C51, calculates beats per minute and sends the result to a PC over UART. The firmware is written in 8051 assembly.

![Breadboard build](images/breadboard.jpg)

## Signal path

Pulse sensor -> Arduino Uno (ADC and hysteresis) -> AT89C51 INT0 -> UART -> CP2102 -> PC serial terminal

The AT89C51 has no ADC, so the Arduino only turns the analog pulse signal into a clean digital pulse. Counting, timing, BPM calculation and classification all run on the 8051.

## Firmware

- **INT0** counts pulses on the falling edge.
- **Timer0** (mode 1, reload 4C00H) gives a 50 ms tick at 11.0592 MHz. A count of 100 ticks makes a 5-second window.
- **BPM** = pulses x 12.
- **Timer1** (mode 2, reload FDH) sets the UART to 9600 baud, 8-N-1.

| Pulses in 5 s | BPM | Output |
|---|---|---|
| 0 to 5 | up to 60 | LOW |
| 6 to 8 | 72 to 96 | NORMAL |
| 9 or more | 108 and above | HIGH |

## Connections

| From | To |
|---|---|
| Pulse sensor output | Arduino A0 |
| Arduino D8 | AT89C51 P3.2 / INT0 (pin 12) |
| AT89C51 P3.1 / TXD (pin 11) | CP2102 RXD |
| Arduino 5V and GND | Breadboard power rails |

![Live readings on a serial terminal](images/live-readings.jpg)

## Limitations

- The 5-second window gives a resolution of 12 BPM. Timing the gap between beats would be finer.
- The LOW and HIGH limits are demonstration values. This is not a medical device.

## Files

- `firmware/heart_rate.a51`: AT89C51 firmware for Keil A51
- `firmware/heart_rate.uvproj`: Keil uVision project
- `arduino/pulse_conditioner.ino`: Arduino front end
