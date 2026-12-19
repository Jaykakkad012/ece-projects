# Fixed-priority bus arbiter with bus parking

Grants a shared bus to one of four masters. Placed 3rd in the TCS Hackathon.

## Behaviour

| Condition | Grant after the clock edge |
|---|---|
| `reset` = 1 | `0001` (M0), overriding any request |
| `req[3]` = 1 | `1000` (M3, highest priority) |
| `req[3:2]` = 01 | `0100` (M2) |
| `req[3:1]` = 001 | `0010` (M1) |
| `req[3:0]` = 0001 | `0001` (M0, lowest priority) |
| `req` = 0000 | Unchanged: the bus stays parked on the last master |

## Interface

| Signal | Width | Direction | Description |
|---|---|---|---|
| `clk` | 1 | in | All state updates on the rising edge |
| `reset` | 1 | in | Synchronous reset |
| `req` | 4 | in | One request bit per master |
| `grant` | 4 | out | One-hot grant |

## Design

- A combinational priority encoder selects `next_grant`.
- A 4-bit register loads `next_grant` on each rising clock edge, giving one cycle of latency.
- When no master is requesting, the current grant is fed back. Parking needs no extra state.

## Verification

The self-checking testbench compares the design with an independent reference model, which scans the masters in a loop instead of repeating the design's if-else chain. It covers reset, reset during an active request, all 16 request combinations, one-hot grants, bus parking and clock-edge-only updates. Every check passes in Icarus Verilog.

```
iverilog -o tcs_sim rtl/tcs.v tb/tcs_tb.v
vvp tcs_sim
```

Expected result: `ALL TESTS PASSED`.

The ModelSim screenshots below are from the original hackathon testbench, before the reset-during-request test was added.

![ModelSim transcript](images/modelsim-transcript.png)

![ModelSim waveform](images/modelsim-waveform.png)

## Limitations

- A constant request from M3 can starve the other masters. Round-robin arbitration would fix this.
- `req` must already be synchronous to `clk`.

## Files

- `rtl/tcs.v`: arbiter
- `tb/tcs_tb.v`: testbench
- `quartus/`: Quartus II 13.0 SP1 project for Cyclone II EP2C35
