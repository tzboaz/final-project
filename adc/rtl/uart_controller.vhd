library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity uart_controller is
    generic ( TARGET_SAMPLES : integer := 10000 );
    port (
        clk, reset, memory_done, rx_done, tx_busy : in std_logic;
        rx_data   : in std_logic_vector(7 downto 0);
        bram_dout : in std_logic_vector(11 downto 0);
        rd_en, tx_start : out std_logic;
        tx_data   : out std_logic_vector(7 downto 0)
    );
end uart_controller;

architecture rtl of uart_controller is
    type state_type is (IDLE, WAIT_START, READ_MEM, SEND_LSB, WAIT_LSB, SEND_MSB, WAIT_MSB);
    signal state : state_type := IDLE;
    signal sample_cnt : integer range 0 to TARGET_SAMPLES := 0;
begin
    process(clk, reset)
    begin
        if reset = '1' then
            state <= IDLE;
            rd_en <= '0';
            tx_start <= '0';
        elsif rising_edge(clk) then
            rd_en <= '0';
            tx_start <= '0'; 
            
            case state is
                when IDLE =>
                    sample_cnt <= 0;
                    if memory_done = '1' then state <= WAIT_START; end if;
                    
                when WAIT_START =>
                    -- Wait for 'S' character from PC
                    if rx_done = '1' and rx_data = x"53" then 
                        state <= READ_MEM;
                        rd_en <= '1';
                    end if;
                    
                when READ_MEM =>
                    -- Memory requires 1 clock cycle to update output data
                    state <= SEND_LSB;
                    
                when SEND_LSB =>
                    tx_data <= bram_dout(7 downto 0);
                    tx_start <= '1';
                    -- Hold command active ('1') until transmitter acknowledges it started working
                    if tx_busy = '1' then
                        state <= WAIT_LSB;
                    end if;
                    
                when WAIT_LSB =>
                    -- Wait for the long transmission period to complete
                    if tx_busy = '0' then
                        state <= SEND_MSB;
                    end if;
                    
                when SEND_MSB =>
                    tx_data <= "0000" & bram_dout(11 downto 8);
                    tx_start <= '1';
                     -- Wait again for transmitter acknowledge
                    if tx_busy = '1' then
                        state <= WAIT_MSB;
                    end if;
                    
                when WAIT_MSB =>
                     -- Wait for MSB transmission to complete
                    if tx_busy = '0' then
                        if sample_cnt < TARGET_SAMPLES - 1 then
                            sample_cnt <= sample_cnt + 1;
                            rd_en <= '1';       
                            state <= READ_MEM;  -- Return to consume 1 clock cycle for memory output update
                        else
                            state <= IDLE;
                        end if;
                    end if;
            end case;
        end if;
    end process;
end rtl;