##########
# Clocks #
##########

create_clock -name CLK_BOARD -period 10.000 -waveform {0 5} [get_ports CLK_BOARD]

###############
# Input Delay #
###############
# הגדרת השהיית כניסה - עודכן ונוסף פורט ה-UART_RXD החדש
set_input_delay 0 -clock CLK_BOARD -add_delay [get_ports {RESET_BTN SPI_START_BTN SAMPLING_START_BTN SW_IN* SW_PDWN ADC_DATA_IN* UART_RXD}]

################
# Output Delay #
################
# הגדרת השהיית יציאה עבור נוריות הסטטוס, ה-UART והממיר
set_output_delay 0 -clock CLK_BOARD -add_delay [get_ports {LED_* ADC_PDWN_OUT ADC_AUX_OUT ADC_ZSEL_OUT ADC_MUX_SEL* ADC_CLK_OUT SPI_SCLK SPI_CS SPI_SDI UART_TXD}]

##############################
# Pin Locations and Voltages #
##############################

## System Clock & Reset
set_property -dict { PACKAGE_PIN W5   IOSTANDARD LVCMOS33 } [get_ports { CLK_BOARD }];
set_property -dict { PACKAGE_PIN U18  IOSTANDARD LVCMOS33 } [get_ports { RESET_BTN }]; # BTNC

## User Inputs (Buttons & Switches)
set_property -dict { PACKAGE_PIN W19  IOSTANDARD LVCMOS33 } [get_ports { SPI_START_BTN }]; # BTNL
set_property -dict { PACKAGE_PIN T18  IOSTANDARD LVCMOS33 } [get_ports { SAMPLING_START_BTN }]; # BTNU

## Status LEDs
set_property -dict { PACKAGE_PIN U16  IOSTANDARD LVCMOS33 } [get_ports { LED_SPI_DONE }];
set_property -dict { PACKAGE_PIN E19  IOSTANDARD LVCMOS33 } [get_ports { LED_SAMPLING_DONE }];
set_property -dict { PACKAGE_PIN U19  IOSTANDARD LVCMOS33 } [get_ports { LED_WRITING }];

## User Switches
set_property -dict { PACKAGE_PIN V17  IOSTANDARD LVCMOS33 } [get_ports { SW_IN0 }];
set_property -dict { PACKAGE_PIN V16  IOSTANDARD LVCMOS33 } [get_ports { SW_IN1 }];
set_property -dict { PACKAGE_PIN W16  IOSTANDARD LVCMOS33 } [get_ports { SW_PDWN }];

## Pmod JB - ADC Controls
set_property -dict { PACKAGE_PIN J3  IOSTANDARD LVCMOS33 } [get_ports { ADC_ZSEL_OUT }];
set_property -dict { PACKAGE_PIN L3  IOSTANDARD LVCMOS33 } [get_ports { ADC_MUX_SEL[1] }];
set_property -dict { PACKAGE_PIN M2  IOSTANDARD LVCMOS33 } [get_ports { ADC_MUX_SEL[0] }];
set_property -dict { PACKAGE_PIN N2  IOSTANDARD LVCMOS33 } [get_ports { ADC_AUX_OUT }];

## Pmod JC - SPI Interface
set_property -dict { PACKAGE_PIN J1  IOSTANDARD LVCMOS33 } [get_ports { SPI_SDI }];
set_property -dict { PACKAGE_PIN L2  IOSTANDARD LVCMOS33 } [get_ports { SPI_CS }];
set_property -dict { PACKAGE_PIN J2  IOSTANDARD LVCMOS33 } [get_ports { SPI_SCLK }];

## POWER ADC
set_property -dict { PACKAGE_PIN G2  IOSTANDARD LVCMOS33 } [get_ports { ADC_PDWN_OUT }];

## Pmod JA - ADC Data & Clock
set_property -dict { PACKAGE_PIN P18  IOSTANDARD LVCMOS33 } [get_ports { ADC_CLK_OUT }];
set_property -dict { PACKAGE_PIN N17  IOSTANDARD LVCMOS33 } [get_ports { ADC_DATA_IN[11] }];
set_property -dict { PACKAGE_PIN M18  IOSTANDARD LVCMOS33 } [get_ports { ADC_DATA_IN[10] }];
set_property -dict { PACKAGE_PIN K17  IOSTANDARD LVCMOS33 } [get_ports { ADC_DATA_IN[9] }];
set_property -dict { PACKAGE_PIN B16  IOSTANDARD LVCMOS33 } [get_ports { ADC_DATA_IN[8] }];
set_property -dict { PACKAGE_PIN B15  IOSTANDARD LVCMOS33 } [get_ports { ADC_DATA_IN[7] }];
set_property -dict { PACKAGE_PIN A16  IOSTANDARD LVCMOS33 } [get_ports { ADC_DATA_IN[6] }];
set_property -dict { PACKAGE_PIN A14  IOSTANDARD LVCMOS33 } [get_ports { ADC_DATA_IN[5] }];
set_property -dict { PACKAGE_PIN R18  IOSTANDARD LVCMOS33 } [get_ports { ADC_DATA_IN[4] }];
set_property -dict { PACKAGE_PIN P17  IOSTANDARD LVCMOS33 } [get_ports { ADC_DATA_IN[3] }];
set_property -dict { PACKAGE_PIN M19  IOSTANDARD LVCMOS33 } [get_ports { ADC_DATA_IN[2] }];
set_property -dict { PACKAGE_PIN L17  IOSTANDARD LVCMOS33 } [get_ports { ADC_DATA_IN[1] }];
set_property -dict { PACKAGE_PIN C16  IOSTANDARD LVCMOS33 } [get_ports { ADC_DATA_IN[0] }];

## USB-UART Bridge 
set_property -dict { PACKAGE_PIN B18  IOSTANDARD LVCMOS33 } [get_ports { UART_RXD }]; 
set_property -dict { PACKAGE_PIN A18  IOSTANDARD LVCMOS33 } [get_ports { UART_TXD }]; 

##########################
# Configuration Settings #
##########################
set_property CFGBVS VCCO [current_design] 
set_property CONFIG_VOLTAGE 3.3 [current_design]