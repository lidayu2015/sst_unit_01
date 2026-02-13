--/*======================================================*/
--/*           Copyright(c)   ,    Co., Ltd.          */
--/*                 ALL RIGHTS RESERVED                  */
--/* Product: COMMON CONTROL                              */
--/* Filename: EPP.vhd                           			 */
--/* Description: Manthester code Clk Div  file				 */
--/* Author:     				                            */
--/* Date:    -6-19                                     */
--/*======================================================*/
library ieee;                                 
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
entity clk_Div is
port(clk:in std_logic;
	  nReset : in std_logic;
     Clk_8Div,Clk_4Div:buffer std_logic);
end clk_Div;
architecture behav of clk_Div is
--signal a,b:integer:=0;
begin   

--/**********************************************************************
--功能描述:  分频时钟模块
--输　  入:  模块时钟，复位信号
--输　  出:  4分频时钟,8分频时钟
--作　  者:    
--最后修改:    年6月19日          
--***********************************************************************/	
process(clk,nReset)
variable b : integer range 0 to 7;
begin
  if nReset = '0' then
		Clk_4Div		<= '0';
		b				:= 0;
  elsif clk'event and clk='1' then
	  if b = 3 then
		  Clk_4Div 	<= '1';
		  Clk_8Div		<= not Clk_8Div;
		  b		 	:= 0;
	  else
		  Clk_4Div 	<= '0';
		  b			:= b + 1;
	  end if;
  end if; 
end process;   
--/**********************************************************************
--功能描述:  8分频时钟模块
--输　  入:  模块时钟，复位信号
--输　  出:  8分频时钟
--作　  者:    
--最后修改:    年6月19日          
--***********************************************************************/	
--process(clk)
--variable a : integer range 0 to 7;
--begin
--  if nReset = '0' then
--		Clk_8Div			<= '0';
--		a				:= 0;
--  elsif clk'event and clk='1' then
--	  if a = 3 then
--		  a		:= 0;
--		  
--	  else
--		  a		:=	a + 1;
--	  end if;
--  end if;
--end process;   

end behav;