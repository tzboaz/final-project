library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_system_with_uart_top is
end tb_system_with_uart_top;

architecture behavior of tb_system_with_uart_top is

    component system_with_uart_top
    port (
        CLK_BOARD         : in  std_logic;
        RESET_BTN         : in  std_logic;
        SPI_START_BTN     : in  std_logic;
        SAMPLING_START_BTN: in  std_logic;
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
    end component;

    signal CLK_BOARD          : std_logic := '0';
    signal RESET_BTN          : std_logic := '0';
    signal SPI_START_BTN      : std_logic := '0';
    signal SAMPLING_START_BTN : std_logic := '0';
    signal SW_IN0             : std_logic := '0';
    signal SW_IN1             : std_logic := '0';
    signal SW_PDWN            : std_logic := '0';
    signal UART_RXD           : std_logic := '1'; 
    signal ADC_DATA_IN        : std_logic_vector(11 downto 0) := (others => '0');

    signal LED_SPI_DONE       : std_logic;
    signal LED_SAMPLING_DONE  : std_logic;
    signal LED_WRITING        : std_logic;
    signal ADC_PDWN_OUT       : std_logic;
    signal ADC_AUX_OUT        : std_logic;
    signal ADC_ZSEL_OUT       : std_logic;
    signal ADC_MUX_SEL        : std_logic_vector(1 downto 0);
    signal ADC_CLK_OUT        : std_logic;
    signal SPI_SCLK           : std_logic;
    signal SPI_CS             : std_logic;
    signal SPI_SDI            : std_logic;
    signal UART_TXD           : std_logic;

    constant CLK_PERIOD : time := 10 ns;

    -- UART Bit Time Configuration (115200 Baud Rate)
    constant BAUD_PERIOD : time := 8.68 us;

begin

    uut: system_with_uart_top port map (
        CLK_BOARD         => CLK_BOARD,
        RESET_BTN         => RESET_BTN,
        SPI_START_BTN     => SPI_START_BTN,
        SAMPLING_START_BTN=> SAMPLING_START_BTN,
        SW_IN0            => SW_IN0,
        SW_IN1            => SW_IN1,
        SW_PDWN           => SW_PDWN,
        LED_SPI_DONE      => LED_SPI_DONE,
        LED_SAMPLING_DONE => LED_SAMPLING_DONE,
        LED_WRITING       => LED_WRITING,
        ADC_PDWN_OUT      => ADC_PDWN_OUT,
        ADC_AUX_OUT       => ADC_AUX_OUT,
        ADC_ZSEL_OUT      => ADC_ZSEL_OUT,
        ADC_MUX_SEL       => ADC_MUX_SEL,
        ADC_DATA_IN       => ADC_DATA_IN,
        ADC_CLK_OUT       => ADC_CLK_OUT,
        SPI_SCLK          => SPI_SCLK,
        SPI_CS            => SPI_CS,
        SPI_SDI           => SPI_SDI,
        UART_RXD          => UART_RXD,
        UART_TXD          => UART_TXD
    );

    clk_process :process
    begin
        CLK_BOARD <= '0';
        wait for CLK_PERIOD/2;
        CLK_BOARD <= '1';
        wait for CLK_PERIOD/2;
    end process;

    stim_proc: process
        -- Helper procedure to send one byte via RX line (emulating MATLAB/PC)
        procedure send_uart_byte(data : std_logic_vector(7 downto 0)) is
        begin
            -- Start bit ('0')
            UART_RXD <= '0';
            wait for BAUD_PERIOD;
            -- Data bits (LSB first)
            for i in 0 to 7 loop
                UART_RXD <= data(i);
                wait for BAUD_PERIOD;
            end loop;
            -- Stop bit ('1')
            UART_RXD <= '1';
            wait for BAUD_PERIOD;
        end procedure;

    begin
        -- 1. System Initialization and Reset
        RESET_BTN <= '1';
        wait for 100 ns;
        RESET_BTN <= '0';
		
        -- In Xilinx simulation, clk_wiz requires ~100 us to lock and output stable clocks.
        report ">>> Waiting for PLL clocks to lock (approx 100us)..." severity note;
        wait for 105 us; 

        -- 2. Start Sampling (Pulse button to populate BRAM with simulated data)
        report ">>> Starting BRAM memory sampling..." severity note;
        SAMPLING_START_BTN <= '1';
        wait for 150 ns; -- Brief pulse duration
        SAMPLING_START_BTN <= '0';

        -- 3. Wait for 10,000 samples to be written
        -- Writing 10,000 samples at a 10MHz clock rate takes exactly 1 ms.
        wait until LED_SAMPLING_DONE = '1';
        report ">>> Sampling complete! 10000 samples stored in BRAM." severity note;
        
        wait for 10 us;

        -- 4. Request Read from PC via UART (Send character 'S' = 0x53)
        report ">>> Sending 'S' command from PC via UART to start data transmission..." severity note;
        send_uart_byte(x"53");

        -- 5. Wait to observe data transmission back on the TX line
        -- The FPGA will begin transmitting data after receiving the command.
        report ">>> Waiting to observe FPGA UART_TXD transmission..." severity note;
        
        wait;
    end process;

end behavior;