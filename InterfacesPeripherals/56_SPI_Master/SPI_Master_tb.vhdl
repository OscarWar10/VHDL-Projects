library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity SPI_Master_tb is

end SPI_Master_tb;

architecture sim of SPI_Master_tb is

    -- Bits Are Sent/Received Every 1000 ns Which Is The Period Of SCLK. Total SPI Frame Takes 8 Times That, Plus An Extra Time For Preparation And Finalization.
    constant TIME_BETWEEN_SPI_FRAMES : time := 8100 ns;
    
    signal CLK_i : std_logic := '0';
    signal RST_i : std_logic;
    signal DATA_TO_SEND_i : std_logic_vector(7 downto 0) := x"00";
    signal DATA_TO_SEND_OK_i : std_logic := '0';
    signal MISO_i : std_logic := '0';
    signal MOSI_i : std_logic;
    signal SCLK_i : std_logic;
    signal SS_i : std_logic;
    signal DATA_RECEIVED_i : std_logic_vector(7 downto 0);
    signal DATA_RECEIVED_OK_i : std_logic;
    
    
begin

    -- DUT: Device Under Test.
    DUT : entity work.SPI_Master
    
        generic map(
            CLK_FREQUENCY                               => 100000000,
            SCLK_FREQUENCY                              => 1000000)
        
        port map(
            CLK                                         => CLK_i,
            RST                                         => RST_i,
            DATA_TO_SEND                                => DATA_TO_SEND_i,
            DATA_TO_SEND_OK                             => DATA_TO_SEND_OK_i,
            MISO                                        => MISO_i,
            MOSI                                        => MOSI_i,
            SCLK                                        => SCLK_i,
            SS                                          => SS_i,
            DATA_RECEIVED                               => DATA_RECEIVED_i,
            DATA_RECEIVED_OK                            => DATA_RECEIVED_OK_i);
            
            
    CLK_i <= not CLK_i after 5 ns;
    
    main : process
    
        procedure start_process(data_send : std_logic_vector(7 downto 0)) is
        begin
            -- Load Data Master Sends To Slave.
            DATA_TO_SEND_i <= data_send;
            DATA_TO_SEND_OK_i <= '1';
            MISO_i <= '1';                                              -- Master Always Receives '1's from Slave --> Complete Data "FF".
            wait for 10 ns;
            DATA_TO_SEND_OK_i <= '0';
        end procedure;
        
    begin
        RST_i <= '1';
        wait for 100 ns;
        RST_i <= '0';
        
        start_process(x"10");                                           -- Send Data x"10" To Slave, Receive Data x"FF" from Slave.
        wait for TIME_BETWEEN_SPI_FRAMES;
        
        start_process(x"33");                                           -- Send Data x"33" To Slave, Receive Data x"FF" from Slave.
        wait for TIME_BETWEEN_SPI_FRAMES;
        
        start_process(x"80");                                           -- Send Data x"80" To Slave, Receive Data x"FF" from Slave.
        wait for TIME_BETWEEN_SPI_FRAMES;
        
    
    
        wait;                       -- Stop Simulation.
    end process;
    
end sim;