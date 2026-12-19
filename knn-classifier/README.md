# KNN classifier in Verilog

Classifies a point (x, y) as class 0 or class 1 from its three nearest training samples. The logic is fully combinational.

| Parameter | Value |
|---|---|
| K | 3 |
| Features | 2, 8 bits each |
| Training samples | 11, fixed in the RTL |
| Distance | Manhattan, 9 bits |
| Target device | Altera Cyclone II EP2C35 |

## How it works

1. Compute `|x - xi| + |y - yi|` for every training sample in parallel. The largest possible distance is 510, so 9 bits are enough.
2. Find the smallest distance, record its class and replace it with 511 so that it is not picked again. Repeat three times.
3. Output the majority class.

Manhattan distance needs only subtraction, comparison and addition, so the design uses no multipliers.

## Run the test

```
iverilog -o knn_tb rtl/knn_classifier.v tb/knn_classifier_tb.v
vvp knn_tb
```

The testbench applies eight points covering both classes, the edges and the boundary region. Expected last line: `All 8 tests passed`.

## Quartus II results

Full compilation in Quartus II 13.0 SP1 for EP2C35F672C6:

| Result | Value |
|---|---|
| Logic elements | 1,493 of 33,216 (4%) |
| Registers | 0 |
| Embedded multipliers | 0 |
| Pins | 17 |
| Worst input-to-output delay (slow model) | 142.0 ns, `test_y[5]` to `predicted` |

## Limitations

- The three selection stages are chained, so the combinational path is long: 142 ns limits it to about 7 million classifications per second. Pipeline registers between the stages would raise the throughput.
- Training samples are fixed at synthesis. A larger set would need block RAM and a sequential search.

## Files

- `rtl/knn_classifier.v`: classifier
- `tb/knn_classifier_tb.v`: testbench
- `quartus/`: Quartus II 13.0 SP1 project for Cyclone II EP2C35, with board pin assignments
