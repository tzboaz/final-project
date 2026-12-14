# Hardware: KiCad projects

KiCad 10 projects for the two custom converter boards (2-layer, hand-solderable 1206 passives).

| Folder | Board | Schematic | Notes |
|---|---|---|---|
| [`dac-board/`](dac-board/) | AD9742 12-bit current-output DAC + MCP4131 digital pot (full-scale current control) + reference-select switch + SMA output | [PDF](dac-board/dac-schematic.pdf) | Fabricated and **working** |
| [`adc-board-rev2/`](adc-board-rev2/) | AD8284 4-ch AFE/ADC + LP5910 1.8 V LDO + 3 SMA inputs | [PDF](adc-board-rev2/adc-rev2-schematic.pdf) | **Rev 2.** Adds the clock-input network (100 Ω + AC coupling, CLK− decoupled to GND instead of tied), VREF decoupling (0.1 µF ‖ 1 µF) and input filter caps. Not yet fabricated |

Each folder has the KiCad project (`.kicad_pro`), the schematic (`.kicad_sch`), the layout (`.kicad_pcb`) and the project-local symbol/footprint libraries for parts that are not in the standard KiCad libraries (AD9742, AD8284, MCP4131, LP5910, Samtec TSM-130, DPDT switch).

To open a board, open its `.kicad_pro` file in KiCad 10 or later. The original project names are kept, because KiCad ties reference designators to the project name.

Third-party 3D models (STEP) for the AD8284, LP5910 and Samtec connector are not included because of their vendor license terms. The 3D viewer shows those parts without a body. The models can be downloaded from the manufacturers' sites and placed in `adc-board-rev2/foot/3D/`.

The design process and the reasons for the rev-1 → rev-2 changes are described in the [project report](../docs/final-report.pdf) (sections 3 to 5).
