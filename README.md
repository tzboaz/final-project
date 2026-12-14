# Multi-Layer Z — Non-Invasive Impedance Measurement of Multi-Layer Materials

B.Sc. final project in Electrical & Electronics Engineering, Lev Academic Center (Jerusalem College of Technology).

A measurement system that injects a wideband **Sinc current pulse (1 kHz – 3 MHz)** into a multi-layer material through coplanar electrodes, samples the resulting voltage drop, and extracts the **dielectric constant of each layer separately**, including the inner layer, without touching it.

📄 **[Full project report (PDF, Hebrew)](docs/final-report.pdf)** · **[Poster (PDF)](docs/poster.pdf)**

The motivating application is assessing the quality of a **blood unit inside its sealed bag**. Today, a unit's usability is decided only by a fixed expiration date, so many good units are thrown away.

![System block diagram](docs/images/system-block-diagram.png)

## How it works

1. **Excitation.** An FPGA (Digilent Basys 3, Artix-7) streams 12-bit samples of a Sinc-difference waveform to an **AD9742** current-output DAC at 10 MSPS. A single pulse covers the whole 1 kHz – 3 MHz band, so no frequency sweep is needed.
2. **Measurement.** The voltage across the material is sampled by an **AD8284** ADC/AFE (4-ch mux, LNA, PGA, anti-alias filter, 12-bit ADC) at 10 MSPS.
3. **Acquisition.** The FPGA stores 10,000 samples in BRAM and sends them to a PC over UART.
4. **Processing.** MATLAB performs Electrical Impedance Spectroscopy (EIS). Two measurements at different electrode spacings, combined with an analytical coplanar-capacitor model, are solved for the inner-layer dielectric constant.

![Excitation waveform](docs/images/excitation-waveform.png)

## Repository structure

| Folder | Contents |
|---|---|
| [`dac/`](dac/) | Excitation path: waveform ROM playback, DAC clocking, SPI driver for the MCP4131 digital potentiometer that sets the DAC full-scale current |
| [`adc/`](adc/) | Acquisition path: AD8284 SPI configuration, sample capture to BRAM, UART link to the PC, MATLAB receiver script |
| [`hardware/`](hardware/) | KiCad projects (schematic + layout) for the DAC board and ADC board rev 2 |
| [`docs/`](docs/) | [Full project report](docs/final-report.pdf) (Hebrew, with English abstract), [poster](docs/poster.pdf) and figures |

The DAC and ADC run on **two separate Basys 3 boards**. The Basys 3 exposes only 32 Pmod I/O pins, while the ADC interface needs 21 pins and the DAC interface needs 19.

## Hardware: custom PCBs

Two dedicated 2-layer PCBs ([KiCad sources](hardware/) · schematics: [DAC](hardware/dac-board/dac-schematic.pdf), [ADC rev 2](hardware/adc-board-rev2/adc-rev2-schematic.pdf)) were designed in **KiCad** (schematic → ERC → footprints → placement → manual routing → DRC → Gerbers), manufactured, and hand-assembled. Hand soldering was combined with solder paste reflowed on a Voltera hot plate.

| DAC board (AD9742) | ADC board (AD8284), rev 1 |
|---|---|
| ![DAC board](docs/images/dac-board-photo.png) | ![ADC board](docs/images/adc-board-photo.png) |

**DAC board.** AD9742 12-bit current-output DAC. The full-scale current is set by `R_SET` = 2 kΩ fixed + MCP4131 10 kΩ digital pot (SPI), giving about 3.2 to 18.5 mA. The fixed resistor is a hardware limit that keeps the output under the 20 mA maximum whatever the firmware does. A DPDT switch selects the internal or external reference, and the output goes through an SMA connector.

**ADC board.** AD8284 with an on-board LP5910 LDO (3.3 V → 1.8 V), per-pin decoupling, and three SMA analog inputs. The FPGA controls the mux, input impedance (ZSEL), power-down and overflow flag (SFLAG).

## Results

- **Design flow:** both FPGA designs passed simulation, synthesis and place & route.
- **DAC board: working.** The output voltage on 50/100/120 Ω loads matched the expected values. The digital pot changed the output current over the designed range.

  ![DAC output on 100 Ω](docs/images/dac-output-100ohm.png)

- **ADC board rev 1: not working.** Supply, analog input, mux selection (confirmed through SFLAG) and the SPI/clock signals were all verified, yet the data bus stayed at logic 0. Root-cause analysis against the datasheet points to the **single-ended clock input circuit**: CLK− was tied directly to GND and the AC-coupling network was missing. The missing VREF decoupling and input filter capacitors were also found. **Rev 2** fixes all three issues but has not been fabricated yet.

| ADC rev 1 | ADC rev 2 (fixed) |
|---|---|
| ![ADC rev 1](docs/images/adc-board-3d-rev1.png) | ![ADC rev 2](docs/images/adc-board-3d-rev2.png) |

## Lessons learned

- DRC and continuity checks show that the board matches the schematic. They cannot show that the schematic is correct. Before releasing Gerbers, compare the design line by line against the datasheet application circuit.
- Fine-pitch packages (TQFP with exposed pad) cannot be inspected or reworked in a basic lab. Add test points on the clock, supplies, reference and some data lines.

## Future work

- Fabricate and validate ADC rev 2, then run end-to-end measurements.
- Add the recommended AD9742 supply decoupling and use the AD8284 differential inputs for better SNR.
- Merge everything onto a single board with one FPGA.
- Use the multiple ADC channels for a reference channel or for measuring several bags in parallel.

## Tools

VHDL · Xilinx Vivado (Clocking Wizard, Block Memory Generator) · KiCad · MATLAB · logic analyzer / PicoScope

## My contribution

*Boaz Tzelnik*

- Designed both converter PCBs (AD9742 DAC board and AD8284 ADC board) in KiCad, from component selection and schematic to routing and Gerbers.
- Wrote the FPGA (VHDL) interface logic for both boards: waveform playback, SPI configuration of the digital potentiometer and the ADC, sample capture to BRAM and the UART link to MATLAB.
- Assembled the boards, brought them up in the lab, found the root cause of the ADC board failure and redesigned it (rev 2).

## Team

Boaz Tzelnik, Yonatan Ramati, Hagai Dimnik. Supervisor: Dr. Marcelo David.
