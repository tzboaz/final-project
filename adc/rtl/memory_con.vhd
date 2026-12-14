library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity memory_con is
    Generic (
        ADDR_WIDTH : integer := 14;
        TARGET_SAMPLES : integer := 10000 
    );
    Port (
        clk             : in  STD_LOGIC; 
        reset           : in  STD_LOGIC;
        
        sampling_start  : in  STD_LOGIC; 
        
		adc_data_in     : in  STD_LOGIC_VECTOR(11 downto 0);
        
        rd_en           : in  STD_LOGIC; -- input from the uart if 'S' is sending
        
        --BRAM IP
        bram_addr       : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
        bram_din        : out STD_LOGIC_VECTOR(11 downto 0);
        bram_we         : out STD_LOGIC_VECTOR(0 downto 0);
        bram_ena        : out STD_LOGIC; 
        
        writing_active  : out STD_LOGIC;
        done            : out STD_LOGIC
    );
end memory_con;

architecture Behavioral of memory_con is
    
    signal wr_ptr       : unsigned(ADDR_WIDTH-1 downto 0) := (others => '0');
    signal rd_ptr       : unsigned(ADDR_WIDTH-1 downto 0) := (others => '0');
    
    signal is_writing   : std_logic := '0';
    signal latency_cnt  : integer range 0 to 7 := 0; 
    signal pipe_valid   : std_logic := '0';
    signal all_done     : std_logic := '0';
begin

    process(clk, reset)
    begin
        if reset = '1' then
            wr_ptr <= (others => '0');
            rd_ptr <= (others => '0');
            is_writing <= '0';
            pipe_valid <= '0';
            latency_cnt <= 0;
            all_done <= '0';
            bram_ena <= '0';
            bram_we <= "0";
        elsif falling_edge(clk) then
            
            -- 1. Idle and Start Sampling Phase
            if sampling_start = '1' and is_writing = '0' and all_done = '0' then
                is_writing <= '1';
                latency_cnt <= 0;
                pipe_valid <= '0';
            end if;

             -- 2. Write Phase (Capture Mode)
            if is_writing = '1' then
                bram_we <= "1"; -- WE stays asserted (High) during write mode
                
                 -- Account for 7-cycle Pipeline Latency
                if pipe_valid = '0' then
                    if latency_cnt < 7 then
                        latency_cnt <= latency_cnt + 1;
                    else
                        pipe_valid <= '1';
                    end if;
                    bram_ena <= '0';
                else
                    -- Active Write Operation
                    bram_addr <= std_logic_vector(wr_ptr);
                    bram_din  <= adc_data_in;
                    bram_ena  <= '1'; 
                    
					 -- Check stop condition: Compare 14-bit unsigned address pointer with TARGET_SAMPLES - 1
                    if wr_ptr = to_unsigned(TARGET_SAMPLES - 1, ADDR_WIDTH) then 
                        is_writing <= '0';
                        all_done <= '1'; -- Flag indicating data capture completion
                        bram_ena <= '0';
                    else
                        wr_ptr <= wr_ptr + 1;
                    end if;
                end if;

            -- 3. Read Phase (Read Mode) - Active only after all_done is set
            elsif all_done = '1' and rd_en = '1' then
                bram_we   <= "0";  -- Ensure read mode (WE=0)
                bram_addr <= std_logic_vector(rd_ptr);
                bram_ena  <= '1'; -- Enable memory for data retrieval
                rd_ptr    <= rd_ptr + 1; -- Increment read address pointer
            
            else
                -- Power-saving Idle state: Memory is disabled
                bram_ena <= '0';
                bram_we  <= "0";
            end if;
			
        end if;
    end process;

    writing_active <= is_writing;
    done <= all_done;

end Behavioral;



-- SIMULATION NOTE: Code functions correctly in simulation. However, verify the 7-cycle initial 
-- latency mechanism to ensure no valid ADC samples are missed or dropped during startup.