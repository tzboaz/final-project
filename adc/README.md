# ADC path: acquisition, storage and UART link

FPGA design (Basys 3) that configures the **AD8284** ADC/AFE over SPI, captures 10,000 samples at 10 MSPS into BRAM, and sends them to a PC over UART on request.

## Files

| File | Description |
|---|---|
| `rtl/system_with_uart_top.vhd` | **Top level**: `system_top` + UART interface |
| `rtl/system_top.vhd` | Clocking (10 / 100 MHz), ADC clock forwarding through `ODDR`, wiring of SPI / memory / control blocks |
| `rtl/Master_spi.vhd` | SPI master that sends the AD8284 init sequence (gain, AAF cutoff, filter tune, output format, device update) |
| `rtl/memory_con.vhd` | BRAM controller: capture 10,000 samples (after pipeline-latency skip), then read-out mode |
| `rtl/in_interface.vhd` | Registers user switches to the ADC control lines (mux select, power-down, AUX, ZSEL) |
| `rtl/uart_interface_top.vhd` | UART wrapper: `uart_rx` + `uart_tx` + `uart_controller` |
| `rtl/uart_controller.vhd` | Waits for `'S'` from the PC, then streams every sample as 2 bytes (LSB, then MSB) |
| `rtl/uart_rx.vhd`, `rtl/uart_tx.vhd` | 8N1 UART, 115200 baud at 10 MHz (`BAUD_DIV = 87`) |
| `tb/` | Testbenches for the full system, `system_top` and the UART interface |
| `constraints/adc.xdc` | Basys 3 pin and timing constraints |
| `matlab/MATLAB_ADC.m` | PC side: opens the COM port, sends `'S'`, rebuilds the 12-bit samples, saves them to Excel and plots |

## Board controls

| Control | Function |
|---|---|
| BTNC (center) | Reset |
| BTNL (left) | Start AD8284 configuration over SPI |
| BTNU (up) | Start sample capture |
| SW0 / SW1 | Analog channel select (`MUX[0]` / `MUX[1]`, SW1 is the MSB) |
| SW2 | ADC power-down |
| LD0 | SPI configuration done |
| LD1 | Sample capture done |
| LD2 | Writing to memory |

## Running a capture

1. Program the FPGA, then press **BTNL** to configure the ADC and **BTNU** to capture.
2. In `matlab/MATLAB_ADC.m`, set `comPort` to your COM port and run the script.
3. Press `S`. The 10,000 samples are received, saved to `.xlsx` and plotted.

## Vivado IP required

- `clk_wiz_0`: Clocking Wizard, 100 MHz in → `clk_out1` = 10 MHz and `clk_out2` = 100 MHz, with `locked`
- `blk_mem_gen_0`: Block Memory Generator, single-port RAM, 12-bit × 16384 (14-bit address)

## Known issues / notes

- `tb/system_top_tb.vhd` was written for an earlier version of `system_top`. It maps a `UART_TXD` port and leaves out the newer debug outputs, so it needs updating before it compiles. Use `tb/tb_system_with_uart_top.vhd` for the full system.
- `Master_spi.vhd`: a logic analyzer showed that the CS-high time between frames is shorter than recommended. A counter that enforces the minimum CS-high time is a planned improvement.
- The hardware status is described in the [main README](../README.md#results). The rev-1 ADC board did not output data, so this path has been verified in simulation and with a test-pattern generator, but not end to end.
