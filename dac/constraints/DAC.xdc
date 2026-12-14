##########
# Clocks #
##########
 
create_clock -name clk_in_100mhz -period 10.000 -waveform {0 5} [get_ports clk_in_100mhz]

###############
# Input Delay #
###############

# הגדרת השהיית כניסה עבור פיני הבקרה והסוויטשים החדשים
set_input_delay 0 -clock clk_in_100mhz -add_delay [get_ports {reset mode_in sleep_in pot_init_btn pot_wiper_switches*}]

################
# Output Delay #
################
 
# הגדרת השהיית יציאה עבור קווי ה-DAC וקווי ה-SPI החדשים לפוטנציומטר
set_output_delay 0 -clock clk_in_100mhz -add_delay [get_ports {dac_clk dac_data* mode_out sleep_out pot_init_done_out pot_sck pot_cs_n pot_sdi}]

##############################
# Pin Locations and Voltages #
##############################

set_property -dict { PACKAGE_PIN W5   IOSTANDARD LVCMOS33 } [get_ports { clk_in_100mhz }];
 
set_property -dict { PACKAGE_PIN U18  IOSTANDARD LVCMOS33 } [get_ports { reset        }];# BTNC 
set_property -dict { PACKAGE_PIN T18  IOSTANDARD LVCMOS33 } [get_ports { pot_init_btn }];# BTNU

set_property -dict { PACKAGE_PIN V17  IOSTANDARD LVCMOS33 } [get_ports { pot_wiper_switches[0] }]; # SW0
set_property -dict { PACKAGE_PIN V16  IOSTANDARD LVCMOS33 } [get_ports { pot_wiper_switches[1] }]; # SW1
set_property -dict { PACKAGE_PIN W16  IOSTANDARD LVCMOS33 } [get_ports { pot_wiper_switches[2] }]; # SW2
set_property -dict { PACKAGE_PIN W17  IOSTANDARD LVCMOS33 } [get_ports { pot_wiper_switches[3] }]; # SW3
set_property -dict { PACKAGE_PIN W15  IOSTANDARD LVCMOS33 } [get_ports { pot_wiper_switches[4] }]; # SW4
set_property -dict { PACKAGE_PIN V15  IOSTANDARD LVCMOS33 } [get_ports { pot_wiper_switches[5] }]; # SW5
set_property -dict { PACKAGE_PIN W14  IOSTANDARD LVCMOS33 } [get_ports { pot_wiper_switches[6] }]; # SW6
set_property -dict { PACKAGE_PIN W13  IOSTANDARD LVCMOS33 } [get_ports { pot_wiper_switches[7] }]; # SW7
set_property -dict { PACKAGE_PIN V2   IOSTANDARD LVCMOS33 } [get_ports { pot_wiper_switches[8] }]; # SW8

set_property -dict { PACKAGE_PIN R2   IOSTANDARD LVCMOS33 } [get_ports { mode_in  }]; # SW15
set_property -dict { PACKAGE_PIN T1   IOSTANDARD LVCMOS33 } [get_ports { sleep_in }]; # SW14

set_property -dict { PACKAGE_PIN N1   IOSTANDARD LVCMOS33 } [get_ports { mode_out  }]; 
set_property -dict { PACKAGE_PIN M1   IOSTANDARD LVCMOS33 } [get_ports { sleep_out }]; 
set_property -dict { PACKAGE_PIN K3   IOSTANDARD LVCMOS33 } [get_ports { dac_clk   }]; 

set_property -dict { PACKAGE_PIN H1   IOSTANDARD LVCMOS33 } [get_ports { dac_data[0] }];# (LSB)
set_property -dict { PACKAGE_PIN K2   IOSTANDARD LVCMOS33 } [get_ports { dac_data[1] }];  
set_property -dict { PACKAGE_PIN H2   IOSTANDARD LVCMOS33 } [get_ports { dac_data[2] }];  
set_property -dict { PACKAGE_PIN G3   IOSTANDARD LVCMOS33 } [get_ports { dac_data[3] }];  
set_property -dict { PACKAGE_PIN J3   IOSTANDARD LVCMOS33 } [get_ports { dac_data[4] }];  
set_property -dict { PACKAGE_PIN L3   IOSTANDARD LVCMOS33 } [get_ports { dac_data[5] }];  
set_property -dict { PACKAGE_PIN M2   IOSTANDARD LVCMOS33 } [get_ports { dac_data[6] }];  
set_property -dict { PACKAGE_PIN N2   IOSTANDARD LVCMOS33 } [get_ports { dac_data[7] }];   
set_property -dict { PACKAGE_PIN J1   IOSTANDARD LVCMOS33 } [get_ports { dac_data[8] }];   
set_property -dict { PACKAGE_PIN L2   IOSTANDARD LVCMOS33 } [get_ports { dac_data[9] }];   
set_property -dict { PACKAGE_PIN J2   IOSTANDARD LVCMOS33 } [get_ports { dac_data[10]}];  
set_property -dict { PACKAGE_PIN G2   IOSTANDARD LVCMOS33 } [get_ports { dac_data[11]}];# (MSB)

set_property -dict { PACKAGE_PIN A14  IOSTANDARD LVCMOS33 } [get_ports { pot_sck  }]; 
set_property -dict { PACKAGE_PIN A16  IOSTANDARD LVCMOS33 } [get_ports { pot_cs_n }];
set_property -dict { PACKAGE_PIN B15  IOSTANDARD LVCMOS33 } [get_ports { pot_sdi  }]; 

set_property -dict { PACKAGE_PIN A15   IOSTANDARD LVCMOS33 } [get_ports { pot_init_done_out }];

##########################
# Configuration Settings #
##########################
set_property CFGBVS VCCO [current_design] 
set_property CONFIG_VOLTAGE 3.3 [current_design]