%% MATLAB UART Interface to FPGA (Verified for your exact VHDL code)
clear; clc; close all;

%% 1. הגדרות פורט התקשורת
comPort = 'COM12';          % <-- שנה לפורט ה-COM האמיתי של ה-FPGA אצלך במחשב
baudRate = 115200;         % קצב תואם ל-BAUD_DIV = 87 בשעון 10MHz
targetSamples = 10000;     % כמות דגימות לקריאה מה-BRAM

fprintf('--- מערכת קליטת נתונים מה-FPGA ---\n');

%% 2. יצירת החיבור הטורי
try
    fpgaSerial = serialport(comPort, baudRate, 'Timeout', 5);
    flush(fpgaSerial); 
    fprintf('החיבור לפורט %s נפתח בהצלחה.\n', comPort);
catch
    error('שגיאה: לא ניתן לפתוח את פורט התקשורת. ודא שהרכיב מחובר ושפורט ה-COM נכון.');
end

%% 3. שידור פקודת הפעלה מהמקלדת
fprintf('\nלחץ על המקש ''S'' במקלדת (ולאחר מכן Enter) כדי לבקש את הדגימות מה-FPGA:\n');
userInput = input('', 's');

if strcmpi(userInput, 's')
    fprintf('שולח פקודת התחלה (''S'' / 0x53) לבקר ה-UART...\n');
    write(fpgaSerial, 'S', 'char'); % שליחת האות S המצופה ב-VHDL
else
    delete(fpgaSerial);
    error('בוטלה הפעולה. לא נלחץ המקש המבוקש.');
end

%% 4. קליטת 10,000 דגימות (פירוק והרכבה לפי קוד ה-VHDL שלך)
fprintf('ממתין לקבלת %d דגימות מהזיכרון...\n', targetSamples);
samples = zeros(targetSamples, 1); 

tic; 
for i = 1:targetSamples
    try
        % קריאת 2 בתים רצופים עבור הדגימה הנוכחית
        data_bytes = read(fpgaSerial, 2, "uint8");
        
        if length(data_bytes) < 2
            error('התקשורת נקטעה באמצע הזרימה.');
        end
        
        % התאמה מדויקת לקוד ה-VHDL שלך:
        % בית 1 שנשלח הוא ה-LSB (ביטים 7 downto 0)
        % בית 2 שנשלח הוא ה-MSB (ביטים 11 downto 8, מרופדים ב-4 אפסים בראשם)
        lsb_byte  = double(data_bytes(1));
        msb_byte  = double(data_bytes(2));
        
        % שחזור המילה המקורית בת 12 הביטים
        samples(i) = bitshift(msb_byte, 8) + lsb_byte;
        
    catch
        fprintf('שגיאה או תום זמן (Timeout) בקריאת דגימה מספר %d.\n', i);
        break;
    end
end
elapsedTime = toc;
fprintf('הקליטה הסתיימה! משך זמן ההעברה: %.2f שניות.\n', elapsedTime);

% סגירת הפורט ושחרורו לשימוש חוזר
delete(fpgaSerial);

%% 5. שמירת הנתונים לקובץ Excel
excelFileName = 'FPGA_Test_Pattern_Results.xlsx';
fprintf('שומר את הדגימות לתוך קובץ אקסל: %s...\n', excelFileName);
outputTable = table((1:targetSamples)', samples, 'VariableNames', {'Sample_Index', 'ADC_Value'});
writetable(outputTable, excelFileName);
fprintf('הקובץ נשמר בהצלחה בתיקיית העבודה!\n');

%% 6. הצגת גרף ויזואלי מהיר (אימות שן מסור)
figure;
plot(samples, 'LineWidth', 1.5, 'Color', [0.85 0.33 0.1]);
grid on;
title('אנליזת נתוני בדיקה מדומי חומרה (TPG)');
xlabel('אינדקס דגימה (0 עד 9999)');
ylabel('ערך דיגיטלי (12-bit)');