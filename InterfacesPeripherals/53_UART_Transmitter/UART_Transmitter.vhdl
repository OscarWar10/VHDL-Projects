library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

entity UART_Transmitter is

    generic(
        CLK_FREQ                    : integer;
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
    
    -- To Calculate CLK Cycles Between Frame Bits Just Divide CLK Frequency With Baud Rate --> Fclk / BAUD_RATE.
    -- Since This Takes A Lot Of CLK Cycles For Each Bit In Frame, We Use A Different Constant Which Establishes Just 10 CLK Cycles Per Bit.
    -- This Makes Simulations Way Shorter But Still Usefull To See If Design Works Properly.
    constant INTERVALTIME : integer := 10;                                                                      -- For Simulation.
    signal count : unsigned(3 downto 0);                                                                        -- For Simulation.
    --constant INTERVALTIME : integer := CLK_FREQ / BAUD_RATE;                                                  -- For Implementation.
    --signal count : unsigned(integer(ceil(log2(real(INTERVALTIME)))) - 1 downto 0);                            -- For Implementation.
    signal sendBit : std_logic;                                
    
    type fsm is (IDLE, SENDING, DONE);
    signal act_state, next_state : fsm;
    signal enableSend : std_logic;
    signal rstBitsCount : std_logic;
    
    signal storedData : std_logic_vector(9 downto 0);                                   -- 8 Bits Of Data + Start And Stop Bit.
    
    signal numBitsSent : unsigned(3 downto 0);                                          -- 4 Bits To Count Up To 10 (10 Bits In Frame).

begin

    -- Prescaler.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            count <= (others => '0');
        elsif (CLK'event and CLK = '1') then
            if (enableSend = '1') then
                if (count = INTERVALTIME - 1) then
                    count <= (others => '0');
                else
                    count <= count + 1;
                end if;
            else
                count <= (others => '0');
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
    process(act_state, DATA_OK, numBitsSent) is
    begin
        -- Avoid Latches.
        next_state <= act_state;
        case act_state is
            when IDLE =>
                if (DATA_OK = '1') then next_state <= SENDING; else next_state <= IDLE; end if;
            when SENDING =>
                if (numBitsSent = 11) then next_state <= DONE; else next_state <= SENDING; end if;                    -- 11 Bits Ensures That STOP Bit Remains In TX The Required Duration. 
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
                BUSY <= '1'; rstBitsCount <= '0'; enableSend <= '0';
            when SENDING =>
                BUSY <= '0'; rstBitsCount <= '0'; enableSend <= '1';
            when DONE =>
                BUSY <= '0'; rstBitsCount <= '1'; enableSend <= '0';
            when others =>
                BUSY <= '1'; rstBitsCount <= '0'; enableSend <= '0';                        -- IDLE State Outputs.
        end case;
    end process;
    
    -- 10-Bit Shift Register.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            storedData <= (others => '0');
            TX <= '1';
        elsif (CLK'event and CLK = '1') then
            if (DATA_OK = '1') then
                storedData <= '1' & DATA & '0';                                 -- Add Start And Stop Bit To Frame.
            elsif (sendBit = '1') then
                TX <= storedData(0);                                            -- Assign LSB To TX.
                storedData <=  '1' & storedData(9 downto 1);                    -- Shift Frame.
            end if;
        end if;
    end process;
    
    -- Bits Counter.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            numBitsSent <= (others => '0');
        elsif (CLK'event and CLK = '1') then
            if (rstBitsCount = '1') then                                        -- Reset Count.
                numBitsSent <= (others => '0');
            elsif (sendBit = '1') then                                          -- Add New Bit Sent.
                numBitsSent <= numBitsSent + 1;
            end if;
        end if;
    end process;

end rtl;
