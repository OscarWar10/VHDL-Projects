library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity SPI_Master is

    generic(
        CLK_FREQUENCY               : integer := 100000000;                             -- 100 MHz.
        SCLK_FREQUENCY              : integer := 1000000);                              -- 1 MHz.

    port(
        CLK                         : in std_logic;
        RST                         : in std_logic;
        DATA_TO_SEND                : in std_logic_vector(7 downto 0);
        DATA_TO_SEND_OK             : in std_logic;
        MISO                        : in std_logic;
        MOSI                        : out std_logic;
        SCLK                        : out std_logic;
        SS                          : out std_logic;
        DATA_RECEIVED               : out std_logic_vector(7 downto 0);
        DATA_RECEIVED_OK            : out std_logic);

end SPI_Master;

architecture rtl of SPI_Master is

    constant PRESCALER_TRIGGER : integer := CLK_FREQUENCY / SCLK_FREQUENCY;
    signal count : unsigned(6 downto 0);                                                        -- 6 Bits To Count Up To Total 100 CLK Cycles.
    -- Auxiliar Signal. As SCLK Is An Output Port We Cannot Read From It. We Also Cannot Use It As An INOUT Port, We Need To Communicate This Module With Others.
    -- This Auxiliar Signal Is Used To Read From It And To Assignate It To Port SCLK.
    signal SCLK_aux : std_logic;
    
    type fsm is (IDLE, PROCESSING, DONE);
    signal act_state, next_state : fsm;

    signal storedDataToSend : std_logic_vector(7 downto 0);
    signal storedDataReceived : std_logic_vector(7 downto 0);
    
    signal bitsSent : unsigned(3 downto 0);                                                     -- 4 bits To Count Up To Total 8 Bits In Frame.
    signal enableProcess : std_logic;
    signal endProcess : std_logic;
    
begin

    -- Prescaler.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            count <= (others => '0');
        elsif (CLK'event and CLK = '1') then
            if (enableProcess = '1') then
                if (count = PRESCALER_TRIGGER - 1) then
                    count <= (others => '0');
                else
                    count <= count + 1;
                end if;
            else
                count <= (others => '0');
            end if;
        end if;
    end process;
    SCLK_aux <= '1' when (count = PRESCALER_TRIGGER - 1) else '0';
    
    -- FSM Sequential Process. Store Actual State.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            act_state <= IDLE;
        elsif (CLK'event and CLK = '1') then
            act_state <= next_state;
        end if;
    end process;
    
    -- FSM Combinational Process. Calculate Next State.
    process(act_state, DATA_TO_SEND_OK, bitsSent) is
    begin
        -- Avoid Latches.
        next_state <= act_state;
        case act_state is
            when IDLE =>
                if (DATA_TO_SEND_OK = '1') then next_state <= PROCESSING; else next_state <= IDLE; end if;
            when PROCESSING =>
                if (bitsSent = 8) then next_state <= DONE; else next_state <= PROCESSING; end if;
            when DONE =>
                next_state <= IDLE;
            when others =>
                next_state <= act_state;
         end case;
    end process;
        
    -- FSM Combinational Process. Calculate Output.
    process(act_state) is
    begin
        case act_state is
            when IDLE =>
                enableProcess <= '0'; endProcess <= '0'; SS <= '1';
            when PROCESSING =>
                enableProcess <= '1'; endProcess <= '0'; SS <= '0';
            when DONE =>
                enableProcess <= '0'; endProcess <= '1'; SS <= '0';
            when others =>
                enableProcess <= '0'; endProcess <= '0'; SS <= '1';
        end case;
    end process;

    -- Register Storing Data To Send.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            MOSI <= '0';
        elsif (CLK'event and CLK = '1') then
            if (DATA_TO_SEND_OK = '1') then                     -- Store New Data.
                storedDataToSend <= DATA_TO_SEND;
            elsif (SCLK_aux = '1') then                             -- Send Bit Via MOSI.
                MOSI <= storedDataToSend(0);
                storedDataToSend <= '0' & storedDataToSend(7 downto 1);
            end if;
        end if;
    end process;
    
    -- Register Storing Data Received From Slave.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            DATA_RECEIVED <= (others => '0');
            DATA_RECEIVED_OK <= '0';
        elsif (CLK'event and CLK = '1') then
            if (endProcess = '1') then                                                      -- Update Output With New Data.
                DATA_RECEIVED <= storedDataReceived;
                DATA_RECEIVED_OK <= '1';
            elsif (SCLK_aux = '1') then                                                     -- Shift And Add New Data.
                storedDataReceived <= MISO & storedDataReceived(7 downto 1);
            else
                DATA_RECEIVED_OK <= '0';
            end if;
        end if;
    end process;
    
    -- Bits Sent Counter.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            bitsSent <= (others => '0');
        elsif (CLK'event and CLK = '1') then
            if (endProcess = '1') then
                bitsSent <= (others => '0');
            elsif (SCLK_aux = '1') then
                bitsSent <= bitsSent + 1;
            end if; 
        end if;
    end process;
    
    -- SCLK Assignation.
    SCLK <= SCLK_aux;
    
end rtl;