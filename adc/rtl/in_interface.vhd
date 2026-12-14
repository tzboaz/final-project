library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
entity in_interface is
    Port (
        clk         : in  STD_LOGIC; 
        reset       : in  STD_LOGIC;
		in0         : in  STD_LOGIC;
		in1         : in  STD_LOGIC;
		pdwn_in     : in  STD_LOGIC; -- input for power down, if '1' the user input power down adc, else the power down is from the spi 
		pdwn_out    : out  STD_LOGIC;
		aux         : out  STD_LOGIC; -- if '0' the channel is fom A,B,C,D
		zsel        : out  STD_LOGIC; -- if '1' uts overrides the spi and sets the input impedance to 200K ohm, else the select is from the spi 
		out0        : out  STD_LOGIC; --mux[1,0] the analog channel select
        out1        : out  STD_LOGIC
    );
end in_interface;

architecture Behavioral of in_interface is
    
		signal aux0 : std_logic := '0';
		signal zsel0: std_logic := '1';
    
begin

    aux <= aux0;
    zsel <= zsel0;

    process(clk) 
    begin
        if rising_edge(clk) then
            out0 <= in0;
			out1 <= in1;
			pdwn_out <= pdwn_in;
            
        end if;
    end process;

end Behavioral;