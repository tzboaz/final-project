library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity system_top_tb is
end system_top_tb;

architecture sim of system_top_tb is

    signal clk_board_s          : std_logic := '0';
    signal reset_btn_s          : std_logic := '0';
    signal spi_start_btn_s      : std_logic := '0';
    signal sampling_start_btn_s : std_logic := '0';
    signal rd_en_in_s           : std_logic := '0';
    signal sw_in0_s             : std_logic := '0';
    signal sw_in1_s             : std_logic := '0';
    signal sw_pdwn_s            : std_logic := '0';
    
    signal adc_data_in_s        : std_logic_vector(11 downto 0) := (others => '0');
    signal adc_clk_out_s        : std_logic;
    
    signal led_spi_done_s       : std_logic;
    signal led_sampling_done_s  : std_logic;
    signal led_writing_s        : std_logic;
    
    signal spi_sclk_s, spi_cs_s, spi_sdi_s : std_logic;

    -- הגדרת זמן שעון (100MHz = 10ns)
    constant CLK_PERIOD : time := 10 ns;

begin

    UUT: entity work.system_top
    port map (
        CLK_BOARD          => clk_board_s,
        RESET_BTN          => reset_btn_s,
        SPI_START_BTN      => spi_start_btn_s,
        SAMPLING_START_BTN => sampling_start_btn_s,
        RD_EN_IN           => rd_en_in_s,
        SW_IN0             => sw_in0_s,
        SW_IN1             => sw_in1_s,
        SW_PDWN            => sw_pdwn_s,
        LED_SPI_DONE       => led_spi_done_s,
        LED_SAMPLING_DONE  => led_sampling_done_s,
        LED_WRITING        => led_writing_s,
        ADC_DATA_IN        => adc_data_in_s,
        ADC_CLK_OUT        => adc_clk_out_s,
        ADC_PDWN_OUT       => open,
        ADC_AUX_OUT        => open,
        ADC_ZSEL_OUT       => open,
        ADC_MUX_SEL        => open,
        SPI_SCLK           => spi_sclk_s,
        SPI_CS             => spi_cs_s,
        SPI_SDI            => spi_sdi_s,
        UART_TXD           => open
    );

    -- יצירת שעון 100MHz
    clk_process : process
    begin
        clk_board_s <= '0';
        wait for CLK_PERIOD/2;
        clk_board_s <= '1';
        wait for CLK_PERIOD/2;
    end process;

    -- תרחיש בדיקה (Stimulus Process)
    stim_proc: process
    begin
        -- שלב 1: איפוס המערכת
        reset_btn_s <= '1';
        wait for 100 ns;
        reset_btn_s <= '0';
        
        -- המתנה להתייצבות ה-Clock Wizard (Locked)
        -- בסימולציה זה לוקח כמה מיקרו-שניות
        wait for 5 us; 
        
        -- שלב 2: הפעלת אתחול SPI (דימוי לחיצה על BTNL) [cite: 43-44]
        spi_start_btn_s <= '1';
        wait for 100 ns;
        spi_start_btn_s <= '0';
        
        -- המתנה לסיום רצף ה-SPI (6 רגיסטרים) [cite: 36, 54]
        wait until led_spi_done_s = '1';
        wait for 1 us;

        -- שלב 3: הפעלת איסוף נתונים (דימוי לחיצה על BTNU) [cite: 18]
        sampling_start_btn_s <= '1';
        wait for 100 ns;
        sampling_start_btn_s <= '0';
        
        -- שלב 4: הזרקת נתונים מדומים מה-ADC
        -- נשתמש במונה פשוט כדי לראות שהערכים נכתבים לזיכרון
        for i in 0 to 100 loop -- נדמה רק 100 דגימות לצורך הבדיקה
            wait until falling_edge(adc_clk_out_s); -- הממיר דוגם בירידה [cite: 18]
            adc_data_in_s <= std_logic_vector(to_unsigned(i, 12));
        end loop;

        wait for 10 us;
        report "Simulation Finished Successfully";
        wait;
    end process;

end sim;