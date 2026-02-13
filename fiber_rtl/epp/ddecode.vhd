--/*======================================================*/
--/*           Copyright(c)   ,    Co., Ltd.          */
--/*                 ALL RIGHTS RESERVED                  */
--/* Product: COMMON CONTROL                              */
--/* Filename: EPP.vhd                           			 */
--/* Description: Manthester decode file    					 */
--/* Author:     				                            */
--/* Date:    -6-19                                     */
--/*======================================================*/
library ieee;                                    
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
entity ddecode is
port(clk0					: in std_logic;									--模块时钟
	  Clk_8Div					: in std_logic;									--8分频时钟
	  nReset 				: in std_logic;									--复位信号
     datain					: in std_logic;									--曼码输入
     dataout				: out std_logic									--NRZ码输出
		);
end ddecode;
architecture behav of ddecode is
type states_typ is (IDLE_typ, Detect1_typ,Samp_typ,Buff1_typ);  	--发送FIFO状态
signal state 			: states_typ;
signal co:std_logic_vector(7 downto 0);

begin
--/**********************************************************************
--功能描述:  时钟采样模块
--输　  入:  0分频模块时钟，复位信号，曼码串行数据
--输　  出:  串行曼码数据8位移位寄存器
--作　  者:    
--最后修改:    年6月19日          
--***********************************************************************/	
process(clk0,nReset)
begin
	if nReset = '0' then
		co							<= "00000000";
	elsif clk0'event and clk0='1' then
      co(7 downto 1)			<=co(6 downto 0);					--对串行曼码数据进行8变频采样
      co(0)						<=datain;							--将采样结果存入8为的滑动窗中
   end if;
end process;  

--/**********************************************************************
--功能描述:  解码模块
--输　  入:  0分频模块时钟，复位信号，串行曼码数据8位移位寄存器
--输　  出:  NRZ码串行数据输出
--作　  者:    
--最后修改:    年6月19日          
--***********************************************************************/	 
process (clk0, nReset)
variable	cnt : integer range 0 to 15;
begin
if (nReset = '0') then
	state    <= IDLE_typ;
	dataout  <= '0';
	cnt 		:= 0;
elsif (clk0'event and clk0 = '1') then
		if co = "00000000" or co = "11111111" then						--数据边沿对准判断，实时矫正
			state   						<= IDLE_typ;							--优先级最高，如果数据发生偏移
			dataout						<='1';									--可及时矫正，放置数据错位
			cnt 							:= 0;
		else
			case state is
				when IDLE_typ =>													--空闲状态
					state   				<= Detect1_typ;
					dataout				<='1';
					cnt 					:= 0;
				when Detect1_typ =>												--检测缓存状态
					cnt := cnt + 1;
					if cnt = 6 then 												--延时7个时钟，确保采样时数据对齐
						state   			<= Samp_typ;
					end if;
				when Samp_typ=>													--采样数据判断状态
					if co(6 downto 5)=co(2 downto 1) then					--采样中间两位
						dataout<='1';
					else
						dataout<='0';
					end if;
					state <= Buff1_typ;
					cnt 					:= 0;
				when Buff1_typ =>													--采样缓冲状态
					cnt := cnt + 1;
					if cnt = 7 then 												--延时8个时钟，确保采样时数据对齐
						state   			<= Samp_typ;
					end if;
				when others =>null;
			end case;
		end if;
end if;
end process;
 
end behav;
