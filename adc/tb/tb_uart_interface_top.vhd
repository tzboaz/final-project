library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_uart_interface_top is
-- Testbench entity is always empty
end tb_uart_interface_top;

architecture sim of tb_uart_interface_top is

    -- 1. הגדרות זמן וקצב (מותאם ל-10MHz ול-115200 Baud)
    constant CLK_PERIOD : time := 100 ns; 
    constant BAUD_DIV   : integer := 5;
    constant BIT_TIME   : time := BAUD_DIV * CLK_PERIOD; -- זמן של ביט בודד ב-UART (כ-8.7 מיקרו-שניות)

    -- 2. סיגנלים לחיבור הרכיב הנבדק (DUT)
    signal clk_10m      : std_logic := '0';
    signal sys_reset    : std_logic := '0';
    signal uart_rxd     : std_logic := '1'; -- מצב מנוחה של UART הוא '1'
    signal uart_txd     : std_logic;
    signal memory_done  : std_logic := '0';
    signal bram_dout    : std_logic_vector(11 downto 0) := x"A5C"; -- דגימת בדיקה ראשונה
    signal bram_rd_en   : std_logic;

    -- 3. פרוצדורה לדימוי המחשב - שולחת בייט טורית לפי תקן UART
    procedure send_uart_byte(
        constant data    : in std_logic_vector(7 downto 0);
        signal   rx_line : out std_logic
    ) is
    begin
        rx_line <= '0';                 -- Start Bit
        wait for BIT_TIME; 
        
        for i in 0 to 7 loop
            rx_line <= data(i);         -- Data Bits (נשלח מה-LSB ל-MSB)
            wait for BIT_TIME; 
        end loop;
        
        rx_line <= '1';                 -- Stop Bit
        wait for BIT_TIME; 
    end procedure;

begin

    -- 4. יצירת שעון המערכת (10MHz)
    clk_process: process
    begin
        clk_10m <= '0';
        wait for CLK_PERIOD / 2;
        clk_10m <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    -- 5. חיבור הרכיב שאנחנו בודקים (Device Under Test)
    DUT: entity work.uart_interface_top
        generic map (
            BAUD_DIV       => BAUD_DIV,
            TARGET_SAMPLES => 2 -- נבדוק רק 2 דגימות כדי לחסוך זמן סימולציה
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

    -- 6. תהליך הסימולציה הראשי (Stimulus)
    stim_proc: process
    begin
        -- שלב א: ביצוע Reset חומרתי למערכת
        report "Applying Reset..." severity note;
        sys_reset <= '1';
        wait for 150 ns;
        sys_reset <= '0';
        wait for 500 ns;

        -- שלב ב: הזיכרון מודיע שהוא סיים לאסוף 10,000 דגימות
        report "Asserting MEMORY_DONE..." severity note;
        memory_done <= '1';
        wait for 500 ns;

        -- שלב ג: המחשב שולח את התו 'S' (ערך הקסדצימלי 0x53) כדי להתחיל בקשה
        report "PC Sending 'S' (0x53) to FPGA..." severity note;
        send_uart_byte(x"53", uart_rxd);

        -- שלב ד: ממתינים לראות את תגובת ה-FPGA
        -- ה-FPGA אמור להוציא את bram_rd_en ל-'1' ולשדר את ה-LSB (0x5C) ואחריו את ה-MSB (0x0A)
        wait for 2 ms; 

        -- שלב ה: שינוי הדגימה בזיכרון בזמן שהמערכת רצה
        -- מכיוון שהגדרנו TARGET_SAMPLES = 2, הבקר יבקש דגימה נוספת
        report "Simulating memory advancing to next sample..." severity note;
        bram_dout <= x"F12"; -- דגימה שנייה לבדיקה
        
        -- ממתינים לשידור הדגימה השנייה (0x12 ואז 0x0F)
        wait for 2 ms;

        report "Simulation Finished Successfully! Check the waveforms." severity note;
        wait; -- עצירת הסימולציה
    end process;

end sim;