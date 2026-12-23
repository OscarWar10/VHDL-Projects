library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity SPI_Slave is

    port(
        CLK                             : in std_logic;
        RST                             : in std_logic;
        SCLK                            : in std_logic;
        SS                              : in std_logic;
        MOSI                            : in std_logic;
        DATA_TO_SEND                    : in std_logic_vector(7 downto 0);
        DATA_TO_SEND_OK                 : in std_logic;
        MISO                            : out std_logic;
        DATA_RECEIVED                   : out std_logic_vector(7 downto 0);
        DATA_RECEIVED_OK                : out std_logic);

end SPI_Slave;

architecture rtl of SPI_Slave is

    type fsm is (IDLE, PROCESSING, DONE);
    signal act_state, next_state : fsm;
    signal endProcess : std_logic;

    signal storedDataReceived : std_logic_vector(7 downto 0);
    signal storedDataToSend : std_logic_vector(7 downto 0);
    signal numBits : unsigned(3 downto 0);                                      -- 4 Bits To Count Up To 8 Bits Sent/Received.

begin

    -- Bits Sent/Received Counter.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            numBits <= (others => '0');
        elsif (CLK'event and CLK = '1') then
            if (endProcess = '1') then
                numBits <= (others => '0');
            elsif (SCLK = '1') then
                numBits <= numBits + 1;
            end if;
        end if;
    end process;
    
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
    process(act_state, SS, numBits) is
    begin
        -- Avoid Latches.
        next_state <= act_state;
        case act_state is
            when IDLE =>
                if (SS = '0') then next_state <= PROCESSING; else next_state <= IDLE; end if;
            when PROCESSING =>
                if (SS = '1') then next_state <= IDLE; elsif (numBits = 8) then next_state <= DONE; else next_state <= PROCESSING; end if;
            when DONE =>
                next_state <= IDLE;
            when others =>
                next_state <= act_state;
        end case;
    end process;
    
    -- FSM Combinational Process. Calculate Output.
    endProcess <= '1' when (act_state = DONE) else '0';
    
    -- Register Storing Data Received From Master.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            DATA_RECEIVED <= (others => '0');
            DATA_RECEIVED_OK <= '0';
        elsif (CLK'event and CLK = '1') then
            if (endProcess = '1') then
                DATA_RECEIVED <= storedDataReceived;
                DATA_RECEIVED_OK <= '1';
            elsif (SCLK = '1') then
                storedDataReceived <= MOSI & storedDataReceived(7 downto 1);
            else
                DATA_RECEIVED_OK <= '0';
            end if;
        end if;
    end process;
    
    -- Resgiter Storing Data To Send.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            MISO <= '0';
        elsif (CLK'event and CLK = '1') then
            if (DATA_TO_SEND_OK = '1') then
                storedDataToSend <= DATA_TO_SEND;
            elsif (SCLK = '1') then
                MISO <= storedDataToSend(0);
                storedDataToSend <= '0' & storedDataToSend(7 downto 1);
            end if;
        end if;
    end process;
    
end rtl;