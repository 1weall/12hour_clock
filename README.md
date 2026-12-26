# 12-Hour BCD Digital Clock (Verilog HDL)

A synthesizable, fully synchronous 12-hour digital clock (`01:00:00` to `12:59:59`) with an AM/PM indicator, implemented in Verilog HDL and verified using Icarus Verilog.

---

## Features
* **Single Clock Domain Design:** Entire hierarchy operates on a single positive-edge clock (`posedge clk`) using synchronous enable cascades (`sec_done` and `min_done`) rather than ripple clocks.
* **BCD Encoded Outputs:** Hours, minutes, and seconds are represented in packed 8-bit Binary-Coded Decimal (`[7:4]` tens digit, `[3:0]` ones digit) for direct interface with 7-segment display decoders.
* **Parameterized Sub-Modules:** Reuses a configurable `bcd_counter #(parameter MAX)` module for both tens (`MAX = 5`) and ones (`MAX = 9`) digits in the modulo-60 counters.
* **Accurate 12-Hour Rollover & AM/PM Toggling:** Resets cleanly to `12:00:00 AM` (`pm = 0`), wraps `12` → `01`, and toggles `pm` exclusively on the `11:59:59` → `12:00:00` transition.

---

## Repository Structure
```text
12hour_clock/
├── rtl/
│   ├── top_clock.v        # Top-level module connecting seconds, minutes, and hours
│   ├── mod60_counter.v    # Modulo-60 BCD counter (00–59) and parameterized bcd_counter
│   └── hour_counter.v     # 12-hour BCD counter (01–12) with AM/PM toggle logic
├── sim/
│   └── tb_top_clock.v     # Testbench simulating 12.5 hours (45,000 cycles) with VCD dump
├── .gitignore             # Excludes build artifacts (*.vcd, *.out)
└── README.md
```

---

## Module Hierarchy & Port Interface

### `top_clock` (`rtl/top_clock.v`)

| Port | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `clk` | Input | 1-bit | System clock (1 tick per cycle in simulation) |
| `reset` | Input | 1-bit | Active-high synchronous reset (sets time to `12:00:00 AM`) |
| `hours` | Output | 8-bit | BCD hours (`01` to `12`) |
| `minutes` | Output | 8-bit | BCD minutes (`00` to `59`) |
| `seconds` | Output | 8-bit | BCD seconds (`00` to `59`) |
| `pm` | Output | 1-bit | Meridiem indicator (`0` = AM, `1` = PM) |

### Cascade Logic
1. **`sec_cnt` (`mod60_counter`):** Permanently enabled (`enable = 1'b1`). Asserts `sec_done` for a single clock cycle at `seconds == 8'h59`.
2. **`min_cnt` (`mod60_counter`):** Increments on `sec_done`. Asserts `min_done` for a single clock cycle when both `minutes == 8'h59` and `seconds == 8'h59`.
3. **`hr_cnt` (`hour_counter`):** Increments on `min_done`, handling `09` → `10`, `11` → `12` (with `pm <= ~pm`), and `12` → `01`.

---

## Simulation & Verification

The testbench (`sim/tb_top_clock.v`) generates a `10 ns` period clock (`100 MHz` simulated clock = `1` simulated second per cycle) and runs for `45,000` cycles (`12.5` simulated hours) to verify the `12:59:59 AM` → `01:00:00 AM` and `11:59:59 AM` → `12:00:00 PM` transitions.

### Run with Icarus Verilog
From the root `12hour_clock/` directory:

```bash
# Create build directory if it does not exist
mkdir -p build

# Compile RTL and testbench
iverilog -o build/sim.out rtl/top_clock.v rtl/mod60_counter.v rtl/hour_counter.v sim/tb_top_clock.v

# Execute simulation
vvp build/sim.out
```

### View Waveforms (GTKWave)
```bash
gtkwave build/dump.vcd
```

---

## Future Improvements
* Add a **1 Hz clock-enable generator** module to divide a 50 MHz / 100 MHz board oscillator down to 1-second ticks for physical FPGA deployment.
* Add **7-segment display drivers** to output `hours`, `minutes`, and `seconds` onto onboard HEX displays.
