library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_top_wave_gen is
end tb_top_wave_gen;

architecture Behavioral of tb_top_wave_gen is

    constant CLK_PERIOD_100MHZ : time := 10 ns;  
    
    constant WAVE_DEPTH_TB     : integer := 3000;   
    constant ADDR_WIDTH_TB     : integer := 12;    
    constant CLK_FREQ_HZ_TB    : integer := 10_000_000; 
    constant SPI_FREQ_HZ_TB    : integer := 1_000_000;  

    component top_wave_gen
        generic (
            WAVE_DEPTH   : integer;
            ADDR_WIDTH   : integer;
            CLK_FREQ_HZ  : integer;
            SPI_FREQ_HZ  : integer
        );
        port (
            clk_in_100mhz      : in  std_logic;
            reset              : in  std_logic;
            mode_in            : in  std_logic;
            sleep_in           : in  std_logic;
            mode_out           : out std_logic;
            sleep_out          : out std_logic;
            dac_clk            : out std_logic;
            dac_data           : out std_logic_vector(11 downto 0);
            pot_wiper_switches : in  std_logic_vector(8 downto 0);
            pot_init_btn       : in  std_logic;
            pot_init_done_out  : out std_logic;
            pot_sck            : out std_logic;
            pot_cs_n           : out std_logic;
            pot_sdi            : out std_logic
        );
    end component;

    signal clk_in_100mhz      : std_logic := '0';
    signal reset              : std_logic := '1';
    signal mode_in            : std_logic := '0';
    signal sleep_in           : std_logic := '0';
    signal mode_out           : std_logic;
    signal sleep_out          : std_logic;
    signal dac_clk            : std_logic;
    signal dac_data           : std_logic_vector(11 downto 0);
    signal pot_wiper_switches : std_logic_vector(8 downto 0) := (others => '0');
    signal pot_init_btn       : std_logic := '0';
    signal pot_init_done_out  : std_logic;
    signal pot_sck            : std_logic;
    signal pot_cs_n           : std_logic;
    signal pot_sdi            : std_logic;

    signal sim_end            : boolean := false;

begin

    uut: top_wave_gen
        generic map (
            WAVE_DEPTH   => WAVE_DEPTH_TB,
            ADDR_WIDTH   => ADDR_WIDTH_TB,
            CLK_FREQ_HZ  => CLK_FREQ_HZ_TB,
            SPI_FREQ_HZ  => SPI_FREQ_HZ_TB
        )
        port map (
            clk_in_100mhz      => clk_in_100mhz,
            reset              => reset,
            mode_in            => mode_in,
            sleep_in           => sleep_in,
            mode_out           => mode_out,
            sleep_out          => sleep_out,
            dac_clk            => dac_clk,
            dac_data           => dac_data,
            pot_wiper_switches => pot_wiper_switches,
            pot_init_btn       => pot_init_btn,
            pot_init_done_out  => pot_init_done_out,
            pot_sck            => pot_sck,
            pot_cs_n           => pot_cs_n,
            pot_sdi            => pot_sdi
        );

    clk_process : process
    begin
        while not sim_end loop
            clk_in_100mhz <= '0';
            wait for CLK_PERIOD_100MHZ / 2;
            clk_in_100mhz <= '1';
            wait for CLK_PERIOD_100MHZ / 2;
        end loop;
        wait;
    end process;

    stim_proc: process
    begin
        reset              <= '1';
        pot_init_btn       <= '0';
        pot_wiper_switches <= (others => '0');
        wait for 100 ns; 
        
        reset <= '0';
        wait for 200 ns; 

        assert (dac_data = "000000000000")
            report "ERROR: DAC is transmitting data before initialization button press!"
            severity error;

        pot_wiper_switches <= "100000000"; 
        wait for 1900 ns;
        
        pot_init_btn <= '1';
        wait for 300 ns; 
        pot_init_btn <= '0';

        wait until pot_init_done_out = '1';
        wait for 350 us; 

        reset <= '1';
        wait for 50 ns;
        reset <= '0';
        wait for 100 ns;
        
        pot_wiper_switches <= "001010101";
        wait for 100 ns;
        
        pot_init_btn <= '1';
        wait for 200 ns;
        pot_init_btn <= '0';
        
        wait for 500 ns; 
        pot_wiper_switches <= "111111111"; 
        
        wait until pot_init_done_out = '1';

        for i in 1 to 30 loop
            wait for 100 ns; 
            report "Time: " & time'image(now) & " | dac_data (unsigned value) = " & integer'image(to_integer(unsigned(dac_data)));
        end loop;

        sim_end <= true;
        wait;
    end process;

end Behavioral;