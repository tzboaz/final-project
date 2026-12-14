library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Master_spi is
    Port (
        clk         : in  STD_LOGIC; 
        reset       : in  STD_LOGIC;
        start_init  : in  STD_LOGIC; 
       
        spi_sclk    : out STD_LOGIC;
        spi_cs      : out STD_LOGIC;
        spi_sdi     : out STD_LOGIC;
        done        : out STD_LOGIC  
    );
end Master_spi;

architecture Behavioral of Master_spi is

    
    type state_type is (IDLE, LOAD_FRAME, SEND_BITS, CS_HIGH, FINISH);
    signal state : state_type := IDLE;

    --Predefined sequence array (24 bits: 16-bit instruction + 8-bit data)
    --Structure: [W(0) | W1W0(00) | ADDR(13 bits) | DATA(8 bits)]
    type spi_array is array (0 to 5) of std_logic_vector(23 downto 0);
    constant SPI_CHAIN : spi_array := (
        x"00003C", -- 1.CHIPCONFIG FOR RESTART
		x"001100", -- 2. Flex Gain- Gain Adjustment (17dB) 
        x"000F90", -- 3. Flex Channel input- cutoff frequency
        x"002B40", -- 4. flex Filter- Tune (Self-clearing)
     	x"001400", -- 5. Flex Output mode- offset binary presentation 
        x"00FF01"  -- 6. Device Update (Transfer to Slave Registers) 
    );

    signal reg_ptr    : integer range 0 to 6 := 0;
    signal current_raw_data : std_logic_vector(23 downto 0);
    signal bit_cnt    : integer range 0 to 24 := 0;
    signal sclk_en    : std_logic := '0';
    
    --Frequency Divider for the clock
    signal clk_div    : integer range 0 to 1 := 0;
    signal slow_clk   : std_logic := '0';

begin

 process(clk)
 begin
    if rising_edge(clk) then
        if (reset = '1') then
            slow_clk <= '0';
            clk_div  <= 0;
        elsif clk_div = 1 then  -- -- Counts 0 and 1 (Total 2 cycles per slow_clk half-period)
            clk_div  <= 0;
            slow_clk <= not slow_clk;
        else
            clk_div  <= clk_div + 1;
        end if;
    end if;
end process;

    -- Output clock is active only during an active frame
    spi_sclk <= slow_clk when (sclk_en = '1') else '0';
   
    process(clk, reset)
    begin
        if reset = '1' then
            state <= IDLE;
            spi_cs <= '1';
            spi_sdi <= '0';
            sclk_en <= '0';
            reg_ptr <= 0;
            done <= '0'; 
			
        elsif rising_edge(clk) then
            case state is
                when IDLE =>
                    if start_init = '1' then
                        reg_ptr <= 0;
                        done <= '0';
                        state <= LOAD_FRAME;
                    end if;

                when LOAD_FRAME =>
                    if reg_ptr < 6 then
                        current_raw_data <= SPI_CHAIN(reg_ptr);
                        bit_cnt <= 24;
                        spi_cs <= '0'; -- Assert CS (Low) to start frame 
                        state <= SEND_BITS;
                    else
                        state <= FINISH;
                    end if;

                when SEND_BITS =>
                    -- Change data on falling edge of SPI clock for stability on rising edge
                    if slow_clk = '0' and clk_div = 0 then
                        if bit_cnt > 0 then
                            sclk_en <= '1';
                            spi_sdi <= current_raw_data(bit_cnt-1); -- Send MSB first 
                            bit_cnt <= bit_cnt - 1;
                        else
                            sclk_en <= '0';
                            state <= CS_HIGH;
                        end if;
                    end if;

                when CS_HIGH => -- NOTE: Logic analyzer shows CS high duration is too short. Recommend adding a dedicated cycle counter here to enforce T_CSH (CS High Time). 
                    if clk_div = 1 then -- Brief wait before deasserting CS
                        spi_cs <= '1'; -- Deassert CS (High) to latch register 
                        reg_ptr <= reg_ptr + 1;
                        state <= LOAD_FRAME;
                    end if;

                when FINISH =>
                    done <= '1';
                    state <= FINISH;
            end case;
        end if;
    end process;

end Behavioral;