# UART in Verilog

A small UART (serial transmitter and receiver) written in Verilog, with a baud-rate tick generator and self-checking testbenches. Simulated with Icarus Verilog; waveforms viewed in GTKWave.

## Modules

| Module | File | Description |
| --- | --- | --- |
| `baud_gen` | `rtl/baud_gen.v` | Divides the system clock by `DIVISOR` (default 10) and emits a one-clock-cycle `tick` pulse per bit period. |
| `uart_tx` | `rtl/uart_tx.v` | Transmitter FSM (IDLE, START, DATA, STOP). Loads `data_in` on `tx_start`, sends 8 data bits LSB first, drives `tx_busy` while sending. |
| `uart_rx` | `rtl/uart_rx.v` | Receiver FSM (IDLE, START, DATA, STOP). Confirms the start bit, shifts in 8 bits, outputs `data_out` and pulses `rx_done`. |

Frame format: 1 start bit, 8 data bits (LSB first), 1 stop bit, no parity.

## Loopback waveform

![GTKWave capture of the TX-RX loopback simulation](sim/waveform.jpg)

GTKWave capture of the TX-RX loopback simulation, with `clk`, `data_in`, `rx_data_out`, `tx_start`, `tx_busy` and `tx_wire` visible.

## Repository layout

```
.
├── rtl/    design sources (baud_gen.v, uart_tx.v, uart_rx.v)
├── tb/     testbenches (uart_tx_tb.v, uart_rx_tb.v)
├── sim/    VCD waveform dumps from the testbenches, plus the GTKWave screenshot
├── .gitignore
└── README.md
```

## Testbenches

- `tb/uart_tx_tb.v`: drives `uart_tx` with the baud generator and dumps `uart_tx_test.vcd`.
- `tb/uart_rx_tb.v`: connects `uart_tx` to `uart_rx` in loopback, sends a byte and prints `SUCCESS!` or `FAIL!` comparing transmitted and received data. Dumps `uart_rx_test.vcd`.

## Requirements

- [Icarus Verilog](https://steveicarus.github.io/iverilog/) (`iverilog`, `vvp`)
- [GTKWave](https://gtkwave.sourceforge.net/) for viewing waveforms

## Compile and simulate

From the repository root:

```sh
mkdir -p build sim

# Transmitter testbench
iverilog -o build/uart_tx_tb.vvp tb/uart_tx_tb.v rtl/baud_gen.v rtl/uart_tx.v
(cd sim && vvp ../build/uart_tx_tb.vvp)

# Receiver (loopback) testbench
iverilog -o build/uart_rx_tb.vvp tb/uart_rx_tb.v rtl/baud_gen.v rtl/uart_tx.v rtl/uart_rx.v
(cd sim && vvp ../build/uart_rx_tb.vvp)
```

Running from `sim/` writes the `.vcd` files there. The compiled `.vvp` files are build artifacts and are ignored by git.

## View waveforms

```sh
gtkwave sim/uart_tx_test.vcd
gtkwave sim/uart_rx_test.vcd
```

Pre-generated dumps are included in `sim/`.

## Parameters

Change `DIVISOR` in the testbench (or when instantiating `baud_gen`) to set the number of clock cycles per bit: `baud rate = clk frequency / DIVISOR`.
