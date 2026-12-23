library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity SPI_Slave_tb is

end SPI_Slave_tb;

architecture sim of SPI_Slave_tb is

    -- Bits Are Sent Every 1000 ns Which Is The Period Of SCLK. Total SPI Frame Takes 8 Times That Plus An Extra Time For Preparation And Ending.
    -- Since Waiting Times Are Implemented Inside Process, This Time Has To Be Lower Compared To SPI Master Test Bench.
    constant TIME_BETWEEN_SPI_FRAMES : time := 100 ns;

    signal CLK_i : std_logic := '0';
    signal RST_i : std_logic;
    signal SCLK_i : std_logic := '0';
    signal SS_i : std_logic := '1';
    signal MOSI_i : std_logic := '0';
    signal DATA_TO_SEND_i : std_logic_vector(7 downto 0) := x"00";
    signal DATA_TO_SEND_OK_i : std_logic := '0';
    signal MISO_i : std_logic := '0';
    signal DATA_RECEIVED_i : std_logic_vector(7 downto 0) := x"00";
    signal DATA_RECEIVED_OK_i : std_logic := '0';
    

begin

    -- DUT: Device Under Test.
    DUT : entity work.SPI_Slave
    
        port map(
            CLK                                     => CLK_i,
            RST                                     => RST_i,
            SCLK                                    => SCLK_i,
            SS                                      => SS_i,
            MOSI                                    => MOSI_i,
            DATA_TO_SEND                            => DATA_TO_SEND_i,
            DATA_TO_SEND_OK                         => DATA_TO_SEND_OK_i,
            MISO                                    => MISO_i,
            DATA_RECEIVED                           => DATA_RECEIVED_i,
            DATA_RECEIVED_OK                        => DATA_RECEIVED_OK_i);
            
    
    CLK_i <= not CLK_i after 5 ns;
    
    main : process
    
        procedure start_process(data_send, data_received : std_logic_vector(7 downto 0)) is
        begin
            -- Load Data Slave Sends To Master.
            DATA_TO_SEND_i <= data_send;
            DATA_TO_SEND_OK_i <= '1';
            wait for 10 ns;
            DATA_TO_SEND_OK_i <= '0';
            
            -- Select Slave.
            SS_i <= '0';
            
            -- Transmit 8 Bits : LSB First.
            for i in data_received'reverse_range loop
                MOSI_i <= data_received(i);
                -- Generate SCLK Pulses.
                wait for 990 ns;
                SCLK_i <= '1';
                wait for 10 ns;
                SCLK_i <= '0';
            end loop;
            
            -- End Communication.
            wait for 10 ns;
            SS_i <= '1';
        end procedure;
        
    begin
        RST_i <= '1';
        wait for 100 ns;
        RST_i <= '0';
        
        start_process(x"01", x"10");                                -- Send Data x"10" To Master, Receive x"10" From Master.
        wait for TIME_BETWEEN_SPI_FRAMES;
        
        start_process(x"AA", x"55");                                -- Send Data x"AA" To Master, Receive x"55" From Master.
        wait for TIME_BETWEEN_SPI_FRAMES;
        
        start_process(x"13", x"31");                                -- Send Data x"13" To Master, Receive x"31" From Master.
        wait for TIME_BETWEEN_SPI_FRAMES;
    
        wait;                       -- Stop Simulation.
    end process;
    
end sim;
