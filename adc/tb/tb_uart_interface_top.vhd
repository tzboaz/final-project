library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_uart_interface_top is
-- Testbench entity is always empty
end tb_uart_interface_top;

architecture sim of tb_uart_interface_top is

    -- 1. Timing: 10 MHz clock; BAUD_DIV is reduced from 87 to 5 to shorten the simulation
    constant CLK_PERIOD : time := 100 ns; 
    constant BAUD_DIV   : integer := 5;
    constant BIT_TIME   : time := BAUD_DIV * CLK_PERIOD; -- duration of one UART bit (0.5 us with BAUD_DIV = 5)

    -- 2. DUT signals
    signal clk_10m      : std_logic := '0';
    signal sys_reset    : std_logic := '0';
    signal uart_rxd     : std_logic := '1'; -- UART idle level is '1'
    signal uart_txd     : std_logic;
    signal memory_done  : std_logic := '0';
    signal bram_dout    : std_logic_vector(11 downto 0) := x"A5C"; -- first test sample
    signal bram_rd_en   : std_logic;

    -- 3. PC model: sends one byte serially (8N1)
    procedure send_uart_byte(
        constant data    : in std_logic_vector(7 downto 0);
        signal   rx_line : out std_logic
    ) is
    begin
        rx_line <= '0';                 -- Start Bit
        wait for BIT_TIME; 
        
        for i in 0 to 7 loop
            rx_line <= data(i);         -- Data bits, LSB first
            wait for BIT_TIME; 
        end loop;
        
        rx_line <= '1';                 -- Stop Bit
        wait for BIT_TIME; 
    end procedure;

begin

    -- 4. System clock (10 MHz)
    clk_process: process
    begin
        clk_10m <= '0';
        wait for CLK_PERIOD / 2;
        clk_10m <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    -- 5. Device under test
    DUT: entity work.uart_interface_top
        generic map (
            BAUD_DIV       => BAUD_DIV,
            TARGET_SAMPLES => 2 -- only 2 samples to keep the simulation short
        )
        port map (
            CLK_10M     => clk_10m,
            SYS_RESET   => sys_reset,
            UART_RXD    => uart_rxd,
            UART_TXD    => uart_txd,
            MEMORY_DONE => memory_done,
            BRAM_DOUT   => bram_dout,
            BRAM_RD_EN  => bram_rd_en
        );

    -- 6. Stimulus
    stim_proc: process
    begin
        -- Step A: reset
        report "Applying Reset..." severity note;
        sys_reset <= '1';
        wait for 150 ns;
        sys_reset <= '0';
        wait for 500 ns;

        -- Step B: memory reports that sample capture is done
        report "Asserting MEMORY_DONE..." severity note;
        memory_done <= '1';
        wait for 500 ns;

        -- Step C: the PC sends 'S' (0x53) to request the data
        report "PC Sending 'S' (0x53) to FPGA..." severity note;
        send_uart_byte(x"53", uart_rxd);

        -- Step D: wait for the FPGA response
        -- expected: bram_rd_en pulses, then LSB (0x5C) and MSB (0x0A) are transmitted
        wait for 2 ms; 

        -- Step E: change the memory output while running
        -- with TARGET_SAMPLES = 2 the controller requests one more sample
        report "Simulating memory advancing to next sample..." severity note;
        bram_dout <= x"F12"; -- second test sample
        
        -- wait for the second sample (0x12, then 0x0F)
        wait for 2 ms;

        report "Simulation Finished Successfully! Check the waveforms." severity note;
        wait; -- end of stimulus
    end process;

end sim;