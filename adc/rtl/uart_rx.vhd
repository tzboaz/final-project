library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity uart_rx is
    generic ( BAUD_DIV : integer := 87 ); 
    port (
        clk      : in  std_logic;        -- 10MHz board clock
        rx_line  : in  std_logic;       
        rx_data  : out std_logic_vector(7 downto 0); 
        rx_done  : out std_logic         
    );
end uart_rx;

architecture rtl of uart_rx is
    
    signal clk_cnt   : integer range 0 to BAUD_DIV := 0; 
    signal bit_cnt   : integer range 0 to 9 := 0; 
    signal shift_reg : std_logic_vector(7 downto 0); -- Shift register for serial data collection
    signal receiving : std_logic := '0';             
begin
    process(clk)
    begin
        if rising_edge(clk) then
            rx_done <= '0'; 
           
            if receiving = '0' then
                if rx_line = '0' then 
                    receiving <= '1'; 
                    clk_cnt <= 0;     
                    bit_cnt <= 0;     
                end if;
            else
           
                 -- Mid-bit verification for the first bit (Start Bit)
                if clk_cnt = BAUD_DIV / 2 and bit_cnt = 0 then
                    if rx_line = '0' then 
                        clk_cnt <= 0;
                        bit_cnt <= 1;     -- Proceed to count 8 data bits
                    else
                        receiving <= '0'; -- Glitch/noise detected, return to Idle
                    end if;
                
                -- Sample data bits at full baud period intervals (BAUD_DIV)
                elsif clk_cnt = BAUD_DIV - 1 then
                    clk_cnt <= 0; -- Reset timing counter for next bit
                    
                    if bit_cnt < 9 then
                        -- Sample line and shift into register (LSB to MSB)
                        shift_reg <= rx_line & shift_reg(7 downto 1);
                        bit_cnt <= bit_cnt + 1;
                    else
                        -- Frame complete (10th bit is the Stop Bit)
                        receiving <= '0';    -- Return to Idle
                        rx_data <= shift_reg; -- Drive collected byte to output
                        rx_done <= '1';      -- Assert data ready flag
                    end if;
                else
                    clk_cnt <= clk_cnt + 1; -- Increment timing counter within current bit
                end if;
            end if;
        end if;
    end process;
end rtl;