# UART Transmitter and Receiver in Verilog

![simulate](https://github.com/sathalasaikumar/uart-tx-rx-verilog/actions/workflows/sim.yml/badge.svg)

Live demo: Not applicable (simulation project)

A UART (8 data bits, no parity, 1 stop bit) with a transmitter, a receiver and a loopback testbench. Designed and simulated with open-source tools (Icarus Verilog + GTKWave). FPGA implementation is optional.

## Architecture

![UART architecture](docs/architecture.png)

## UART frame

![UART frame format](docs/frame_format.png)

```
idle  start  D0 D1 D2 D3 D4 D5 D6 D7  stop  idle
 1      0    <------ LSB first ------>  1     1
```

- Start bit: `0`, 8 data bits (LSB first), stop bit: `1`
- Baud rate = clock frequency / `CLKS_PER_BIT`

| Clock | Baud | `CLKS_PER_BIT` |
|---|---|---|
| 50 MHz | 115200 | 434 (default) |
| 50 MHz | 9600 | 5208 |
| 100 MHz | 115200 | 868 |

## FSM design

![TX and RX FSMs](docs/fsm_diagrams.png)

## Modules

| File | Description |
|---|---|
| `rtl/uart_tx.v` | Transmitter. Pulse `tx_start` for one clock with `tx_data`; `tx_busy` is high during the frame. |
| `rtl/uart_rx.v` | Receiver. Two-flop input synchroniser, start-bit validation, samples each bit at the middle of its period, pulses `rx_done` with `rx_data` when the stop bit is valid. |
| `tb/uart_tb.v` | Loopback testbench (TX output wired to RX input), sends `A5, 3C, 00, FF, 55` and checks each byte. |

## Run the simulation

```bash
sudo apt install iverilog gtkwave
make sim     # prints PASS/FAIL per byte
make wave    # open uart.vcd in GTKWave
```

Without `make`:

```bash
iverilog -g2012 -o uart_sim rtl/uart_tx.v rtl/uart_rx.v tb/uart_tb.v
vvp uart_sim
gtkwave uart.vcd
```

For a faster simulation, set `parameter CPB = 16;` in `tb/uart_tb.v`.

## Simulation waveform

![Simulation waveform](docs/waveform.png)

## Possible extensions

Parity bit, 2 stop bits, framing-error flag, TX/RX FIFO, FPGA demo on an iCE40 board (Yosys, nextpnr, openFPGALoader).

## Author

Sathala Sai Kumar

Licensed under the MIT License.
