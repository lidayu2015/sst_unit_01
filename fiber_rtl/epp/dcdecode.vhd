--/*======================================================*/
--/*           Copyright(c)   ,    Co., Ltd.          */
--/*                 ALL RIGHTS RESERVED                  */
--/* Product: COMMON CONTROL                              */
--/* Filename: dcdecode.vhd                         		 */
--/* Description: Manthester code and decode file    		 */
--/* Author:     				                            */
--/* Date:    -6-19                                     */
--/*======================================================*/
library ieee;                                
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity dcdecode is
port(clk			:in std_logic;
	  nReset 	: in std_logic;
	  datain 	: in std_logic;
	  dataout 	: out std_logic;
	  datadein	:in std_logic;
     datadeout	:out std_logic);
end dcdecode;
architecture behav of dcdecode is 
	
signal clk0,Clk_8Div,Clk_4Div		:std_logic;
signal count							:std_logic_vector(1 downto 0);
signal dmcode							:std_logic;

--/**********************************************************************
--功能描述:  分频时钟模块
--输　  入:  模块时钟，复位信号
--输　  出:  分频时钟输出，0分频，8分频，4分频
--作　  者:    
--最后修改:    年6月19日          
--***********************************************************************/	
component clk_Div is
port(	clk					: in std_logic;
		nReset 				: in std_logic;
      Clk_8Div,Clk_4Div		: buffer std_logic);
end component;   
--/**********************************************************************
--功能描述:  曼码编码模块
--输　  入:  8分频，4分频时钟，复位信号，NRZ码输入串行数据
--输　  出:  编码后输出串行数据
--作　  者:    
--最后修改:    年6月19日          
--***********************************************************************/	 
component dcode is
port( clk					: in std_logic;
		Clk_8Div				: in std_logic;
      Clk_4Div				: in std_logic;
		nReset				: in std_logic;
      datain				: in std_logic;
      dataout				: out std_logic);
end component;
--/**********************************************************************
--功能描述:  曼码解码模块
--输　  入:  0分频，8分频时钟，复位信号，曼码输入串行数据
--输　  出:  NRZ码输出串行数据
--作　  者:    
--最后修改:    年6月19日          
--***********************************************************************/	   
component ddecode is
port( clk0					: in std_logic;
      Clk_8Div 			: in std_logic;
		nReset 				: in std_logic;
      datain				: in std_logic;
      dataout				: out std_logic);
end component; 

begin
  u1:clk_Div port map(clk=>clk,nReset=>nReset,Clk_8Div=>Clk_8Div,Clk_4Div=>Clk_4Div);
  u3:dcode port map(clk=>clk,Clk_8Div=>Clk_8Div,Clk_4Div=>Clk_4Div,nReset=>nReset,datain=>datain,dataout=>dataout);
  u4:ddecode port map(clk0=>clk,Clk_8Div=>Clk_8Div,nReset=>nReset,datain=>datadein,dataout=>datadeout);
end behav;