library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library UNISIM;
use UNISIM.VComponents.all;

entity top_wave_gen is
    generic (
        WAVE_DEPTH   : integer := 3000; 
        ADDR_WIDTH   : integer := 12;   
        CLK_FREQ_HZ  : integer := 10_000_000; 
        SPI_FREQ_HZ  : integer := 1_000_000  
    );
    Port (
        clk_in_100mhz      : in  STD_LOGIC;                 
        reset              : in  STD_LOGIC;                    
        mode_in            : in  STD_LOGIC; 
        sleep_in           : in  STD_LOGIC; 
        mode_out           : out STD_LOGIC; 
        sleep_out          : out STD_LOGIC; 
        dac_clk            : out STD_LOGIC;                   
        dac_data           : out STD_LOGIC_VECTOR(11 downto 0);

		pot_wiper_switches : in  std_logic_vector(8 downto 0);		
      
        pot_init_btn       : in  std_logic;
        
        pot_init_done_out  : out std_logic;
       
        pot_sck            : out std_logic;
        pot_cs_n           : out std_logic;
        pot_sdi            : out std_logic
    );
end top_wave_gen; 

architecture Behavioral of top_wave_gen is

    
    component clk_wiz_0
        port (
            clk_in1  : in  std_logic; 
            clk_out1 : out std_logic;
            reset    : in  std_logic; 
            locked   : out std_logic  
        );
    end component; 

    
    component blk_mem_gen_0
        port (
            clka  : in  std_logic; 
            ena   : in  std_logic; 
            addra : in  std_logic_vector(ADDR_WIDTH-1 downto 0); 
            douta : out std_logic_vector(11 downto 0) 
        );
    end component;

   
    component spi_poten
        generic (
            CLK_FREQ_HZ   : integer;
            SPI_FREQ_HZ   : integer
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
    end component;

   
    signal clk_10mhz       : std_logic;
    signal mmcm_locked     : std_logic; 
    signal internal_reset  : std_logic;

    
    signal addr_cnt        : unsigned(ADDR_WIDTH-1 downto 0) := (others => '0');
    signal bram_addr       : std_logic_vector(ADDR_WIDTH-1 downto 0);
    signal bram_dout       : std_logic_vector(11 downto 0); 

    
    type init_state_type is (IDLE_AWAIT_BTN, INIT_START, INIT_WAIT_BUSY, INIT_WAIT_DONE, INIT_COMPLETE);
    signal init_state      : init_state_type := IDLE_AWAIT_BTN;
    
    signal spi_start       : std_logic := '0';
    signal spi_busy        : std_logic;
    signal spi_wiper_val   : std_logic_vector(8 downto 0);
    signal init_done       : std_logic := '0';

begin 

    
    internal_reset <= reset or (not mmcm_locked);
    pot_init_done_out <= init_done;

    
    clk_management_inst : clk_wiz_0
        port map (
            clk_in1  => clk_in_100mhz, 
            clk_out1 => clk_10mhz,     
            reset    => reset,         
            locked   => mmcm_locked    
        );

    bram_addr <= std_logic_vector(addr_cnt);

    bram_inst : blk_mem_gen_0
        port map (
            clka  => clk_10mhz,     
            ena   => '1',           
            addra => bram_addr,     
            douta => bram_dout   
        );

    oddr_clk_inst : ODDR
        port map (
            Q  => dac_clk,          
            C  => clk_10mhz,        
            CE => '1',           
            D1 => '1',              
            D2 => '0',              
            R  => internal_reset,    
            S  => '0' 
        );

    pot_spi_controller_inst : spi_poten
        generic map (
            CLK_FREQ_HZ => CLK_FREQ_HZ,
            SPI_FREQ_HZ => SPI_FREQ_HZ
        )
        port map (
            clk         => clk_10mhz,
            rst         => internal_reset,
            start       => spi_start,
            wiper_value => spi_wiper_val,
            sck         => pot_sck,
            cs_n        => pot_cs_n,
            sdi         => pot_sdi,
            busy        => spi_busy
        );

   
    pot_init_fsm_proc: process(clk_10mhz, internal_reset)
    begin
        if internal_reset = '1' then
            init_state    <= IDLE_AWAIT_BTN;
            spi_start     <= '0';
            init_done     <= '0';
        elsif rising_edge(clk_10mhz) then
            case init_state is
                
				when IDLE_AWAIT_BTN =>
                    spi_start <= '0';
                    init_done <= '0';
                    if pot_init_btn = '1' then
                        if unsigned(pot_wiper_switches) > 256 then
                            spi_wiper_val <= "100000000"; 
                        else
                            spi_wiper_val <= pot_wiper_switches; 
                        end if;
                        init_state    <= INIT_START;
                    end if;

                when INIT_START =>
                    spi_start  <= '1';
                    init_done  <= '0';
                    init_state <= INIT_WAIT_BUSY;
                
                when INIT_WAIT_BUSY =>
                    spi_start <= '0'; 
                    if spi_busy = '1' then
                        init_state <= INIT_WAIT_DONE;
                    end if;
                
              
                when INIT_WAIT_DONE =>
                    if spi_busy = '0' then
                        init_state <= INIT_COMPLETE;
                    end if;
                
                
                when INIT_COMPLETE =>
                    init_done <= '1';
                    
                when others =>
                    init_state <= IDLE_AWAIT_BTN;
            end case;
        end if;
    end process;

   
    addr_controller_proc: process(clk_10mhz, internal_reset)
    begin
        if internal_reset = '1' or init_done = '0' then 
            addr_cnt <= (others => '0'); 
        elsif rising_edge(clk_10mhz) then 
            if addr_cnt = to_unsigned(WAVE_DEPTH - 1, ADDR_WIDTH) then 
                addr_cnt <= (others => '0'); 
            else 
                addr_cnt <= addr_cnt + 1; 
            end if; 
        end if;
    end process;

   
    dac_output_sync_proc: process(clk_10mhz, internal_reset)
    begin
        if internal_reset = '1' or init_done = '0' then 
            dac_data <= (others => '0'); 
        elsif falling_edge(clk_10mhz) then 
            dac_data <= bram_dout; 
        end if; 
    end process;

    mode_out  <= mode_in; 
    sleep_out <= sleep_in; 

end Behavioral;