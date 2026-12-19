# Full-custom PMOS logic layout

Transistor-level design and layout of `F = AB' + C(D' + A)` using only PMOS devices, drawn in Microwind 3.0 (0.12 um, 6-metal CMOS).

![Layout](images/layout.png)

## Circuit

The factored form needs five literals instead of six, so the circuit uses five logic transistors and one PMOS load with its gate at VSS. PMOS conducts on a low gate, so inputs A and C are applied in complemented form.

![Schematic](images/schematic.png)

![Stick diagram](images/stick-diagram.png)

## Simulation

The output matches the truth table for all 16 input combinations.

![Simulation](images/simulation.png)

| Parameter | Result |
|---|---|
| Supply | 1.2 V |
| VOH | 1.11 V (pattern ABCD = 1001) |
| VOL | 0.22 to 0.23 V (pattern 0001, settled) |
| tpLH / tpHL | 4 ps / 28 ps (input A' to F) |
| Rise time | below 10 ps |
| Fall time | about 4 to 5 ns |
| Average power | 31.24 uW |

The fall is slow because only the weak PMOS load pulls the output down. Static current also flows whenever the output is high, which is why complementary CMOS is normally used instead.

## Limitations

- Design-rule and layout-versus-schematic checks have not been run.
- Rise and fall times are read from the plots, so they are approximate.

## Files

- `layout/pmos_logic.MSK`: Microwind layout
