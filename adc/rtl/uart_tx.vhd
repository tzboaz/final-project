library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
entity uart_tx is
    generic ( BAUD_DIV : integer := 87 ); 
    port (
        clk      : in  std_logic;
        tx_start : in  std_logic;
        tx_data  : in  std_logic_vector(7 downto 0);
        tx_line  : out std_logic := '1';
        tx_busy  : out std_logic := '0'
    );
end uart_tx;

architecture rtl of uart_tx is
    signal clk_cnt : integer range 0 to BAUD_DIV-1 := 0;
    signal bit_cnt : integer range 0 to 10 := 0; -- 10 bits per frame: start + 8 data + stop
    signal shift_reg : std_logic_vector(9 downto 0) := (others => '1'); 
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if bit_cnt = 0 then 
                tx_busy <= '0';
                tx_line <= '1';
                if tx_start = '1' then
                    shift_reg <= '1' & tx_data & '0'; -- Load full frame (Stop + Data + Start)
                    bit_cnt <= 10;
                    clk_cnt <= 0;
                    tx_busy <= '1';
                end if;
            else
                if clk_cnt = BAUD_DIV - 1 then
                    clk_cnt <= 0;
                    tx_line <= shift_reg(0);             -- Output current bit
                    shift_reg <= '1' & shift_reg(9 downto 1); -- Shift right
                    bit_cnt <= bit_cnt - 1;
                else
                    clk_cnt <= clk_cnt + 1;
                end if;
            end if;
        end if;
    end process;
end rtl;