library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity UART_Transmitter is

    generic(
        BAUD_RATE                   : integer);

    port(
        CLK                         : in std_logic;
        RST                         : in std_logic;
        DATA                        : in std_logic_vector(7 downto 0);
        DATA_OK                     : in std_logic;
        TX                          : out std_logic;
        BUSY                        : out std_logic);

end UART_Transmitter;

architecture rtl of UART_Transmitter is
    
    -- CLK Cycles Between Frame Bits.
    --constant INTERVALTIME : integer := 100000000 / BAUD_RATE;                         -- For Implementation --> Fclk / BAUD_RATE.
    constant INTERVALTIME : integer := 10;                                              -- For Simulation.

    type fsm is (IDLE, SENDING);
    signal act_state, next_state : fsm;
    signal loadData : std_logic;
    signal enableTransmission : std_logic;

    signal storedData : std_logic_vector(9 downto 0);
    
    signal sendBit : std_logic;
    signal count : unsigned(15 downto 0);                                           -- 16 Bits To Cover All Possible Baud_Rates.
    
    signal bitsSent : unsigned(3 downto 0);

begin

    -- Prescaler.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            count <= (others => '0');
        elsif (CLK'event and CLK = '1') then
            if (enableTransmission = '1') then
                if (count = INTERVALTIME - 1) then
                    count <= (others => '0');
                else
                    count <= count + 1;
                end if;
            end if;
        end if;
    end process;
    sendBit <= '1' when (count = INTERVALTIME - 1) else '0';
    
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
    process(act_state, DATA_OK, bitsSent) is
    begin
        -- Avoid Latches.
        next_state <= act_state;
        case act_state is
            when IDLE =>
                if (DATA_OK = '1') then next_state <= SENDING; else next_state <= IDLE; end if;
            when SENDING =>
                if (bitsSent = 11) then next_state <= IDLE; else next_state <= SENDING; end if;
            when others =>
                next_state <= act_state;
        end case;
    end process;
    
    -- FSM Combinational Process. Calculate Output.
    process(act_state, DATA_OK, bitsSent) is
    begin
        case act_state is
            when IDLE =>
                if (DATA_OK = '1') then loadData <= '1'; enableTransmission <= '1'; BUSY <= '1'; else loadData <= '0'; enableTransmission <= '0'; BUSY <= '0'; end if;
            when SENDING =>
                if (bitsSent < 11) then loadData <= '0'; enableTransmission <= '1'; BUSY <= '1'; else loadData <= '0'; enableTransmission <= '0'; BUSY <= '0'; end if;
            when others =>
                loadData <= '0'; enableTransmission <= '0'; BUSY <= '0';
        end case;
    end process;

    -- 10-Bit Register.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            storedData <= (others => '0');
            TX <= '1';                                                  -- IDLE State.
        elsif (CLK'event and CLK = '1') then
            if (loadData = '1') then
                storedData <= '1' & DATA & '0';                         -- Add Start And Stop Bits To Transmitted Data.
            elsif (sendBit = '1') then
                TX <= storedData(0);
                storedData <= '1' & storedData(9 downto 1);             -- Shift Data.
            end if;
        end if;
    end process;
    
    -- Bits Counter.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            bitsSent <= (others => '0');
        elsif (CLK'event and CLK = '1') then
            if (bitsSent = 11) then
                bitsSent <= (others => '0');
            elsif (sendBit = '1') then
                bitsSent <= bitsSent + 1;
            end if;
        end if;
    end process;

end rtl;