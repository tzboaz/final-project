# DAC path: Sinc excitation generator

FPGA design (Basys 3) that drives the **AD9742** 12-bit current-output DAC and configures the **MCP4131** digital potentiometer that sets the DAC full-scale current.

## Files

| File | Description |
|---|---|
| `rtl/top_wave_gen.vhd` | Top level: clocking (100 → 10 MHz), waveform ROM address counter, DAC data/clock output, potentiometer init FSM |
| `rtl/spi_poten.vhd` | SPI master (mode 0,0, MSB first, 16-bit frame) that writes the MCP4131 wiper register |
| `tb/tb_top_wave_gen.vhd` | Testbench: reset, pot initialization, waveform playback |
| `constraints/DAC.xdc` | Basys 3 pin and timing constraints |
| `mem/dac_wave_data.coe` | Waveform samples (3000 × 12-bit) used to initialize the Block Memory Generator ROM |

## Operation

1. Set the wiper value (0–256) on switches **SW0–SW8**. Values above 256 are clamped.
2. Press **BTNU**. The FPGA sends the SPI frame to the MCP4131, which sets `R_SET` and therefore the DAC full-scale current (about 3.2 mA to 18.5 mA).
3. Once the pot is configured, the ROM is played back continuously at 10 MSPS to the DAC. The data changes on the falling clock edge, and the DAC clock is forwarded through an `ODDR`.
4. **SW15** controls `MODE` (binary / two's complement). **SW14** controls `SLEEP`. **BTNC** is reset.

## Vivado IP required

The design instantiates two Vivado IP cores that are not included in this repository:

- `clk_wiz_0`: Clocking Wizard, 100 MHz in → 10 MHz out, with `reset` and `locked`
- `blk_mem_gen_0`: Block Memory Generator, single-port ROM, 12-bit × 4096, initialized from `mem/dac_wave_data.coe`
