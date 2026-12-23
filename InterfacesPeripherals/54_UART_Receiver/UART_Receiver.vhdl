library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity UART_Receiver is

    generic(
        BAUD_RATE                       : integer;
        NUM_SAMPLES                     : integer);

    port(
        CLK                             : in std_logic;
        RST                             : in std_logic;
        RX                              : in std_logic;
        DATA                            : out std_logic_vector(7 downto 0);
        DATA_OK                         : out std_logic;
        BUSY                            : out std_logic);

end UART_Receiver;

architecture rtl of UART_Receiver is

    --constant SAMPLETIME : integer := (100000000 / BAUD_RATE) / NUM_SAMPLES;                       -- For Implementation.
    constant SAMPLETIME : integer := 10 / 5;                                                         -- For Simulation.
    signal count : unsigned(15 downto 0);
    signal enSample : std_logic;
    
    type fsm is (IDLE, RECEIVING);
    signal act_state, next_state : fsm;
    signal enableReception : std_logic;
    signal endReception : std_logic;
    signal DATA_OK_aux : std_logic;
    
    signal samples : std_logic_vector(NUM_SAMPLES - 1 downto 0);
    
    signal frame : std_logic_vector(9 downto 0);                                    -- 10-Bit Frame Including Start And Stop Bits.
    
    signal finalSample : std_logic;    
    
    signal numSamples : unsigned(2 downto 0);                                       -- 3 Bits To Count Up To 5 Samples.
    signal storeBit : std_logic;
    
    signal numBitsReceived : unsigned(4 downto 0);                                  -- 4 Bits To Count Up To 10 Bits.                       

begin

    -- Prescaler.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            count <= (others => '0');
        elsif (CLK'event and CLK = '1') then
            if (enableReception = '0') then
                count <= (others => '0');
            elsif (count = SAMPLETIME - 1) then
                count <= (others => '0');
            else
                count <= count + 1;
            end if;
        end if;
    end process;
    enSample <= '1' when (count = SAMPLETIME - 1) else '0';
    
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
    process(act_state, RX, numBitsReceived) is
    begin
        case act_state is
            when IDLE =>
                if (RX = '0') then next_state <= RECEIVING; else next_state <= IDLE; end if;
            when RECEIVING =>
                if (numBitsReceived = 10) then next_state <= IDLE; else next_state <= RECEIVING; end if;
            when others =>
                next_state <= act_state;
        end case;
    end process;
    
    -- FSM Combinational Process. Calculate Output.
    process(act_state, RX, numBitsReceived) is
    begin
        -- Default Values.
        BUSY <= '0'; enableReception <= '0'; endReception <= '0'; DATA_OK_aux <= '0';
        case act_state is
            when IDLE =>
                if (RX = '0') then BUSY <= '1'; enableReception <= '1'; end if;
            when RECEIVING =>
                if (numBitsReceived = 10) then endReception <= '1'; DATA_OK_aux <= '1'; else BUSY <= '1'; enableReception <= '1'; end if;
            when others =>
                enableReception <= '0'; endReception <= '0'; DATA_OK_aux <= '0';
        end case;
    end process;
    
    -- Samples Register.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            samples <= (others => '0');
        elsif (CLK'event and CLK = '1') then
            if (enSample = '1') then
                samples <= samples(NUM_SAMPLES - 2 downto 0) & RX;
            end if;
        end if;
    end process;

    -- Samples Veryfier. Checks Number Of 1s And Determines By Majority Final Bit Received.
    process(samples) is
        variable numOnes : integer;
    begin
        numOnes := 0;
        for i in samples'range loop
            if (samples(i) = '1') then
                numOnes := numOnes + 1;
            end if;
        end loop;
        
        if (numOnes >= 3) then finalSample <= '1'; else finalSample <= '0'; end if;
    end process;
    
    -- Frame Register.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            frame <= (others => '0');
        elsif (CLK'event and CLK = '1') then
            if (storeBit = '1') then
                frame <= finalSample & frame(9 downto 1);
            end if;
        end if;
    end process;
    
    -- Samples Counter.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            numSamples <= (others => '0');
        elsif (CLK'event and CLK = '1') then
            if (numSamples = 5) then
                numSamples <= (others => '0');
            else
                if (enSample = '1') then
                    numSamples <= numSamples + 1;
                end if;
            end if;
        end if;
    end process;
    storeBit <= '1' when (numSamples = 5) else '0';
    
    -- Bits Counter.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            numBitsReceived <= (others => '0');
        elsif (CLK'event and CLK = '1') then
            if (numBitsReceived = 10) then
                numBitsReceived <= (others => '0');
            else
                if (storeBit = '1') then
                    numBitsReceived <= numBitsReceived + 1;
                end if;
            end if;
        end if;
    end process;
    
    -- Data Register.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            DATA <= (others => '0');
        elsif (CLK'event and CLK = '1') then
            if (endReception = '1') then
                DATA <= frame(8 downto 1);
            end if;
        end if;
    end process;
    
    -- D Flip-Flop.
    process(CLK, RST) is
    begin
        if (RST = '1') then
            DATA_OK <= '0';
        elsif (CLK'event and CLK = '1') then
            DATA_OK <= DATA_OK_aux;
        end if;
    end process;

end rtl;