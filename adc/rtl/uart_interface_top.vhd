library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;


entity uart_interface_top is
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
end uart_interface_top;


architecture Behavioral of uart_interface_top is

    component uart_rx
    generic ( BAUD_DIV : integer := 87 );
    port (
        clk      : in  std_logic;
        rx_line  : in  std_logic;
        rx_data  : out std_logic_vector(7 downto 0);
        rx_done  : out std_logic
    );
    end component;

    component uart_tx
    generic ( BAUD_DIV : integer := 87 );
    port (
        clk      : in  std_logic;
        tx_start : in  std_logic;
        tx_data  : in  std_logic_vector(7 downto 0);
        tx_line  : out std_logic;
        tx_busy  : out std_logic
    );
    end component;

    component uart_controller
    generic ( TARGET_SAMPLES : integer := 10000 );
    port (
        clk         : in  std_logic;
        reset       : in  std_logic;
        memory_done : in  std_logic;
        rx_done     : in  std_logic;
        tx_busy     : in  std_logic;
        rx_data     : in  std_logic_vector(7 downto 0);
        bram_dout   : in  std_logic_vector(11 downto 0);
        rd_en       : out std_logic;
        tx_start    : out std_logic;
        tx_data     : out std_logic_vector(7 downto 0)
    );
    end component;

    signal rx_data_S    : std_logic_vector(7 downto 0);
    signal rx_done_S    : std_logic;
    signal tx_start_S   : std_logic;
    signal tx_data_S    : std_logic_vector(7 downto 0);
    signal tx_busy_S    : std_logic;

begin

    U1: uart_rx 
    generic map ( BAUD_DIV => BAUD_DIV )
    port map (
        clk     => CLK_10M,
        rx_line => UART_RXD,
        rx_data => rx_data_S,
        rx_done => rx_done_S
    );

    U2: uart_tx 
    generic map ( BAUD_DIV => BAUD_DIV )
    port map (
        clk      => CLK_10M,
        tx_start => tx_start_S,
        tx_data  => tx_data_S,
        tx_line  => UART_TXD,
        tx_busy  => tx_busy_S
    );

    U3: uart_controller 
    generic map ( TARGET_SAMPLES => TARGET_SAMPLES )
    port map (
        clk         => CLK_10M,
        reset       => SYS_RESET,
        memory_done => MEMORY_DONE,
        rx_done     => rx_done_S,
        tx_busy     => tx_busy_S,
        rx_data     => rx_data_S,
        bram_dout   => BRAM_DOUT,
        rd_en       => BRAM_RD_EN,
        tx_start    => tx_start_S,
        tx_data     => tx_data_S
    );

end Behavioral;