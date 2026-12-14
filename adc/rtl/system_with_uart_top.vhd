library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity system_with_uart_top is
port (
    
    CLK_BOARD         : in  std_logic; 
    RESET_BTN         : in  std_logic; 
    
    SPI_START_BTN     : in  std_logic;-- TODO: consider triggering from the DAC board's init (board-to-board sync)
	SAMPLING_START_BTN: in  std_logic; -- TODO: consider triggering from the DAC board's init-done signal
    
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
    
    UART_RXD          : in  std_logic;
    UART_TXD          : out std_logic 
);
end system_with_uart_top;

architecture Behavioral of system_with_uart_top is

    
    component system_top is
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
    end component;

    component uart_interface_top is
    generic ( 
        BAUD_DIV       : integer := 87;
        TARGET_SAMPLES : integer := 10000 
    );
    port (
        CLK_10M           : in  std_logic; 
        SYS_RESET         : in  std_logic; 
        UART_RXD          : in  std_logic; 
        UART_TXD          : out std_logic; 
        MEMORY_DONE       : in  std_logic; 
        BRAM_DOUT         : in  std_logic_vector(11 downto 0); 
        BRAM_RD_EN        : out std_logic 
    );
    end component;

    signal clk_10M_stable   : std_logic; 
    signal sys_reset_stable : std_logic; 
    signal sampling_done_S  : std_logic;
    signal bram_dout_S      : std_logic_vector(11 downto 0); 
	--signal fake_adc_data : std_logic_vector(11 downto 0) := (others => '0');
    signal bram_rd_en_S     : std_logic;

begin



    --process(clk_10M_stable)
    --begin
        --if rising_edge(clk_10M_stable) then
            --if sys_reset_stable = '1' then
                --fake_adc_data <= (others => '0');
            --else
                --fake_adc_data <= std_logic_vector(unsigned(fake_adc_data) + 1);
            --end if;
        --end if;
    --end process;

    
    LED_SAMPLING_DONE <= sampling_done_S;

    
    U_SYSTEM: system_top 
    port map (
        CLK_BOARD          => CLK_BOARD,
        RESET_BTN          => RESET_BTN,
        SPI_START_BTN      => SPI_START_BTN,
        SAMPLING_START_BTN => SAMPLING_START_BTN,
        
        RD_EN_IN           => bram_rd_en_S, 
        
        SW_IN0             => SW_IN0,
        SW_IN1             => SW_IN1,
        SW_PDWN            => SW_PDWN,
        LED_SPI_DONE       => LED_SPI_DONE,
        LED_SAMPLING_DONE  => sampling_done_S, 
        LED_WRITING        => LED_WRITING,
        ADC_PDWN_OUT       => ADC_PDWN_OUT,
        ADC_AUX_OUT        => ADC_AUX_OUT,
        ADC_ZSEL_OUT       => ADC_ZSEL_OUT,
        ADC_MUX_SEL        => ADC_MUX_SEL,
        --ADC_DATA_IN        => fake_adc_data,
		ADC_DATA_IN        => ADC_DATA_IN,
        ADC_CLK_OUT        => ADC_CLK_OUT,
        SPI_SCLK           => SPI_SCLK,
        SPI_CS             => SPI_CS,
        SPI_SDI            => SPI_SDI,
        
        CLK_10M_OUT        => clk_10M_stable,   
        SYS_RESET_OUT      => sys_reset_stable, 
        BRAM_DOUT_OUT      => bram_dout_S       
    );

   
    U_UART_INTERFACE: uart_interface_top
    generic map (
        BAUD_DIV       => 87,      
        TARGET_SAMPLES => 10000     
    )
    port map (
      
        CLK_10M     => clk_10M_stable,   
        SYS_RESET   => sys_reset_stable, 
        
        UART_RXD    => UART_RXD,
        UART_TXD    => UART_TXD,         
        
       
        MEMORY_DONE => sampling_done_S,  
        BRAM_DOUT   => bram_dout_S,      
        BRAM_RD_EN  => bram_rd_en_S      
    );

end Behavioral;