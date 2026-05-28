-- Code your design here
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use IEEE.math_real.all;

entity ad5662_if is
Generic (
	--data_bits : positive := 24; -- Number of serial data bits
	sclk_rate : real := 20.0; -- SCLK freq in MHz
    sysclk_rate : real := 125.0 -- System clock freq in MHz
    );
Port (
	clk_i : in std_logic;
    pd_i : in std_logic_vector(1 downto 0);
    val_i : in std_logic_vector(15 downto 0);
    ws_i : in std_logic_vector(1 downto 0);
    syncn_o : out std_logic_vector(1 downto 0);
    sclk_o : out std_logic;
    sdout_o : out std_logic
    );
end entity ad5662_if;
    
architecture rtl of ad5662_if is

constant DATA_BITS : integer := 24;

constant CLK_DIV_TC : integer := integer(ceil(sysclk_rate/(2.0*sclk_rate)));

type state_enum is (IDLE, SYNC, XMIT);
signal state : state_enum;

signal data : std_logic_vector(23 downto 0) := (others => '0');

signal sclk : std_logic := '0';
signal sclk_rise : std_logic;
signal sclk_prev : std_logic;
signal ws_del    : std_logic_vector(1 downto 0);

begin

sclk_gen : process(clk_i) 
	variable clk_div_ctr: unsigned(integer(ceil(log2(real(CLK_DIV_TC))))-1 downto 0) := (others => '0');
begin
	if rising_edge(clk_i) then
    	if clk_div_ctr = CLK_DIV_TC-1 then
        	clk_div_ctr := (others => '0');
            sclk <= not sclk;
		else
        	clk_div_ctr := clk_div_ctr + 1;
        end if;
    end if;
end process;
    
sclk_rise <= sclk and not sclk_prev;
        
data_fsm : process(clk_i)
	--subtype T is integer range 0 to DATA_BITS-1;
	--variable data_cnt : T;
    variable data_cnt : unsigned(integer(ceil(log2(real(DATA_BITS))))-1 downto 0) := (others => '0');
begin
	if rising_edge(clk_i) then
    	sclk_o <= sclk;
        sclk_prev <= sclk;
        
    	case state is
        	when IDLE => 
            	if ws_i /= "00" then
            	    ws_del <= ws_i;
                	data(15 downto 0) <= val_i;
					data(17 downto 16) <= pd_i;
                	state <= SYNC;
                end if;
             when SYNC => 
             	if sclk_rise = '1' then
                	data_cnt := to_unsigned(DATA_BITS-1, data_cnt'length);
             		--syncn_o <= '1';
             		syncn_o <= ws_del;
                	state <= XMIT;
                end if;
             when XMIT =>
             	if sclk_rise = '1' then
        			syncn_o <= (others => '0');
                    sdout_o <= data(to_integer(data_cnt));
                    if data_cnt = 0 then
                    	state <= IDLE;
                        --data_cnt := to_unsigned(DATA_BITS-1, data_cnt'length);
                    else
                    	data_cnt := data_cnt - 1;
                    end if;
                end if;
		end case;
   end if;
end process;

end;
                       
