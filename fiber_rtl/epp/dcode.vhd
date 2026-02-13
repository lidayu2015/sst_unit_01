--/*======================================================*/
--/*           Copyright(c)   ,    Co., Ltd.          */
--/*                 ALL RIGHTS RESERVED                  */
--/* Product: COMMON CONTROL                              */
--/* Filename: EPP.vhd                           			 */
--/* Description: Manthester code file    					 */
--/* Author:     				                            */
--/* Date:    -6-19                                     */
--/*======================================================*/
library ieee;                                
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
entity dcode is
port(clk			: in std_logic;
	  Clk_8Div		: in std_logic;								--8分频时钟
     Clk_4Div	: in std_logic;								--4分频时钟
	  nReset		: in std_logic;								--模块复位信号
     datain:	  in std_logic;								--NRZ串行数据输入
     dataout	: out std_logic);								--曼码串行数据输出
end dcode;

architecture behav of dcode is

signal con: std_logic_vector(1 downto 0);
signal flag:std_logic;

begin

--/**********************************************************************
--功能描述:  时钟采样模块
--输　  入:  8分频模块时钟，4分频时钟
--输　  出:  8分频时钟移位寄存信号
--作　  者:    
--最后修改:    年6月19日          
--***********************************************************************/	  
process(clk,nReset)
begin
	if nReset = '0' then
	con	<= "00";
elsif clk'event and clk='1' then
	if Clk_4Div = '1' then
		con(1)<=con(0);
		con(0)<=Clk_8Div;
	end if;
end if;
end process;

--/**********************************************************************
--功能描述:  曼码编码模块
--输　  入:  8分频时钟移位寄存信号，NRZ串行输入数据
--输　  出:  曼码输出数据
--作　  者:    
--最后修改:    年6月19日          
--***********************************************************************/	  
process(clk,nReset)
begin
if nReset = '0' then
	flag		<= '0';
elsif clk'event and clk='1' then					
	if Clk_4Div = '1' then
		if con="00" or con="11" then								--根据时钟采样数据的边沿和中点，	
			flag<=flag;
		elsif con="10" then
			flag<=not flag;
		else
			if datain='1' then										--判断数据的边沿和中点产生曼码
				flag<=flag;
			else
				flag<=not flag;
			end if;
		end if;
	end if;
end if;
end process;
  
dataout<=flag;														--曼码输出
  
end behav;
