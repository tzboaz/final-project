library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity spi_poten is
    generic (
        CLK_FREQ_HZ   : integer := 10_000_000; 
        SPI_FREQ_HZ   : integer := 1_000_000   
    );
    port (
        clk           : in  std_logic;                     
        rst           : in  std_logic;                     
        start         : in  std_logic;                     
        wiper_value   : in  std_logic_vector(8 downto 0);  
       
        sck           : out std_logic;                    
        cs_n          : out std_logic;                     
        sdi           : out std_logic;                     
        busy          : out std_logic                     
    );
end spi_poten;

architecture Behavioral of spi_poten is

    constant CLK_DIV_MAX : integer := (CLK_FREQ_HZ / (2 * SPI_FREQ_HZ)) - 1;
    
    type state_type is (IDLE, LOWER_CS, TX_LOW, TX_HIGH, RAISE_CS);
    signal current_state : state_type;
    
    signal shift_reg   : std_logic_vector(15 downto 0); 
    signal clk_div     : integer range 0 to CLK_DIV_MAX; 
    signal bit_counter : integer range 0 to 16;          
    signal sck_i       : std_logic;                      

begin
 
    sck <= sck_i;

    process(clk, rst)
    begin
        if rst = '1' then
            current_state <= IDLE;
            cs_n          <= '1';
            sdi           <= '0';
            sck_i         <= '0'; -- SPI Mode 0,0 
            busy          <= '0';
            clk_div       <= 0;
            bit_counter   <= 0;
            shift_reg     <= (others => '0');
            
        elsif rising_edge(clk) then
            case current_state is
                
                --wait for start
                when IDLE =>
                    cs_n    <= '1';
                    sck_i   <= '0';
                    sdi     <= '0';
                    busy    <= '0';
                    clk_div <= 0;
                    
                    if start = '1' then
                        -- Constructing the 16-bit frame:
                        -- Wiper address 0 ("0000") + Write command ("00") + Empty bit ('0') + Wiper value
                        shift_reg     <= "0000" & "00" & '0' & wiper_value;
                        bit_counter   <= 16;
                        busy          <= '1'; 
                        current_state <= LOWER_CS;
                    end if;
                    
                -- Assert Chip Select (LOWER_CS) before starting the clock
                when LOWER_CS =>
                    cs_n <= '0';
                    if clk_div = CLK_DIV_MAX then
                        clk_div       <= 0;
                        current_state <= TX_LOW;
                    else
                        clk_div <= clk_div + 1;
                    end if;
                    
                -- SPI clock low half-cycle: output data to the line
                when TX_LOW =>
                    sck_i <= '0';
                    sdi   <= shift_reg(15); --MSB First
                    
                    if clk_div = CLK_DIV_MAX then
                        clk_div       <= 0;
                        sck_i         <= '1'; -- Transition to high level (rising edge) where the slave samples
                        current_state <= TX_HIGH;
                    else
                        clk_div <= clk_div + 1;
                    end if;
                    
                -- SPI clock high half-cycle: check for bit completion
                when TX_HIGH =>
                    sck_i <= '1';
                    
                    if clk_div = CLK_DIV_MAX then
                        clk_div   <= 0;     
                        shift_reg <= shift_reg(14 downto 0) & '0';
                        
                        if bit_counter = 1 then    
                            bit_counter   <= 0;
                            sck_i         <= '0';
                            current_state <= RAISE_CS;
                        else
                            bit_counter   <= bit_counter - 1;
                            sck_i         <= '0';
                            current_state <= TX_LOW;
                        end if;
                    else
                        clk_div <= clk_div + 1;
                    end if;
                    
                -- End of transmission: De-assert CS_N to latch the data into the device
                when RAISE_CS =>
                    sck_i <= '0';
                    cs_n  <= '1';
                    
                    if clk_div = CLK_DIV_MAX then
                        clk_div       <= 0;
                        busy          <= '0'; 
                        current_state <= IDLE;
                    else
                        clk_div <= clk_div + 1;
                    end if;
                    
                when others =>
                    current_state <= IDLE;
                    
            end case;
        end if;
    end process;

end Behavioral;