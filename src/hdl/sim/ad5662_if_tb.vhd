-- Code your testbench here
library IEEE;
use IEEE.std_logic_1164.all;

entity ad5662_if_tb is
end ad5662_if_tb;

architecture tb of ad5662_if_tb is

signal clk : std_logic := '0';
signal pd : std_logic_vector(1 downto 0);
signal val : std_logic_vector(15 downto 0);
signal ws : std_logic;
signal syncn: std_logic;
signal sclk : std_logic;
signal sdout : std_logic;

signal stop : boolean;

begin

uut: entity work.ad5662_if
port map(
	clk_i => clk,
    pd_i => pd,
    val_i => val,
    ws_i => ws,
    syncn_o => syncn,
    sclk_o => sclk,
    sdout_o => sdout
    );
    
    
clk_gen : process
begin
 while not stop loop
 	wait for 4 ns;
    clk <= not clk;
 end loop;
 wait;
end process;

stim: process
begin
	wait for 100 ns;
	pd <= "00";
    val <= x"AA55";
    wait until rising_edge(clk);
    ws <= '1';
    wait until rising_edge(clk);
    ws <= '0';
    wait for 10000 ns;
    stop <= true;
    wait;
end process;

end;
    
    