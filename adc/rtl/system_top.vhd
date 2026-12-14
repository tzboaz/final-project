library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

library UNISIM;
use UNISIM.VComponents.all;

entity system_top is
port (
    
    CLK_BOARD         : in  std_logic; 
    RESET_BTN         : in  std_logic; 

    SPI_START_BTN     : in  std_logic; 
    SAMPLING_START_BTN: in  std_logic; 
    RD_EN_IN          : in  std_logic; 
    
    SW_IN0            : in  std_logic; 
    SW_IN1            : in  std_logic; 
    SW_PDWN           : in  std_logic; 
   
    LED_SPI_DONE      : out std_logic; 
    LED_SAMPLING_DONE : out std_logic; 
    LED_WRITING       : out std_logic; 
   
    ADC_PDWN_OUT      : out std_logic; 
    ADC_AUX_OUT       : out std_logic; 
    ADC_ZSEL_OUT      : out std_logic; 
    ADC_MUX_SEL       : out std_logic_vector(1 downto 0); 
    
    ADC_DATA_IN       : in  std_logic_vector(11 downto 0); 
    ADC_CLK_OUT       : out std_logic; 
    
    SPI_SCLK          : out std_logic; 
    SPI_CS            : out std_logic; 
    SPI_SDI           : out std_logic; 
    
    CLK_10M_OUT       : out std_logic;                     
    SYS_RESET_OUT     : out std_logic;                     
    BRAM_DOUT_OUT     : out std_logic_vector(11 downto 0)  
);
end system_top;



architecture Behavioral of system_top is

   
    component clk_wiz_0
    port (
        clk_in1: in std_logic; clk_out1: out std_logic; clk_out2: out std_logic; locked: out std_logic
    );
    end component;

    component in_interface
    port (
        clk: in std_logic; reset: in std_logic; in0: in std_logic; in1: in std_logic;
        pdwn_in: in std_logic; pdwn_out: out std_logic; aux: out std_logic;
        zsel: out std_logic; out0: out std_logic; out1: out std_logic
    );
    end component;

    component Master_spi
    port (
        clk: in std_logic; reset: in std_logic; start_init: in std_logic;
        spi_sclk: out std_logic; spi_cs: out std_logic; spi_sdi: out std_logic; done: out std_logic
    );
    end component;

    component memory_con
    generic ( ADDR_WIDTH: integer := 14; TARGET_SAMPLES: integer := 10000 );
    port (
        clk: in std_logic; reset: in std_logic; sampling_start: in std_logic;
        adc_data_in: in std_logic_vector(11 downto 0); rd_en: in std_logic;
        bram_addr: out std_logic_vector(13 downto 0); bram_din: out std_logic_vector(11 downto 0);
        bram_we: out std_logic_vector(0 downto 0); bram_ena: out std_logic;
        writing_active: out std_logic; done: out std_logic
    );
    end component;

    component blk_mem_gen_0
    port (
        clka: in std_logic; ena: in std_logic; wea: in std_logic_vector(0 downto 0);
        addra: in std_logic_vector(13 downto 0); dina: in std_logic_vector(11 downto 0);
        douta: out std_logic_vector(11 downto 0)
    );
    end component;


    signal clk_10M_S, clk_100M_S, locked_S : std_logic;
    signal sys_reset_S      : std_logic;
    signal sclk_internal_S  : std_logic;
    signal b_addr_S         : std_logic_vector(13 downto 0);
    signal b_din_S          : std_logic_vector(11 downto 0);
    signal b_dout_S          : std_logic_vector(11 downto 0);
    signal b_we_S           : std_logic_vector(0 downto 0);
    signal b_ena_S          : std_logic;

begin


    sys_reset_S <= RESET_BTN or (not locked_S);

   
    U0: clk_wiz_0 port map (
        clk_in1 => CLK_BOARD, clk_out1 => clk_10M_S, clk_out2 => clk_100M_S, locked => locked_S
    );
	-- Clock forwarding to the ADC and SPI clock through ODDR primitives
    U1: ODDR port map ( Q => ADC_CLK_OUT, C => clk_10M_S, CE => '1', D1 => '1', D2 => '0', R => sys_reset_S, S => '0' );
    U2: ODDR port map ( Q => SPI_SCLK, C => clk_100M_S, CE => '1', D1 => sclk_internal_S, D2 => sclk_internal_S, R => '0', S => '0' );

    
    U3: in_interface port map (
        clk => clk_100M_S, reset => sys_reset_S, in0 => SW_IN0, in1 => SW_IN1, pdwn_in => SW_PDWN, -- clk ?
        pdwn_out => ADC_PDWN_OUT, aux => ADC_AUX_OUT, zsel => ADC_ZSEL_OUT, 
        out0 => ADC_MUX_SEL(0), out1 => ADC_MUX_SEL(1)
    );

    
    U4: Master_spi port map (
        clk => clk_100M_S, reset => sys_reset_S, start_init => SPI_START_BTN,
        spi_sclk => sclk_internal_S, spi_cs => SPI_CS, spi_sdi => SPI_SDI, done => LED_SPI_DONE
    );

     
    U5: memory_con 
    generic map (ADDR_WIDTH => 14, TARGET_SAMPLES => 10000)
    port map (
        clk            => clk_10M_S, 
        reset          => sys_reset_S, 
        sampling_start => SAMPLING_START_BTN, 
        adc_data_in    => ADC_DATA_IN,
        rd_en          => RD_EN_IN,       
        bram_addr      => b_addr_S, 
        bram_din       => b_din_S, 
        bram_we        => b_we_S, 
        bram_ena       => b_ena_S,
        writing_active => LED_WRITING, 
        done           => LED_SAMPLING_DONE
    );

    
    U6: blk_mem_gen_0 port map (
        clka => clk_10M_S, ena => b_ena_S, wea => b_we_S,
        addra => b_addr_S, dina => b_din_S, douta => b_dout_S
    );
	CLK_10M_OUT   <= clk_10M_S;    
    SYS_RESET_OUT <= sys_reset_S;  
    BRAM_DOUT_OUT <= b_dout_S;    

end Behavioral;


