--/*======================================================*/
--/*           Copyright(c)           */
--/*                 ALL RIGHTS RESERVED                  */
--/* Product: COMMON CONTROL                              */
--/* Filename: FlagDet.vhd                           		 */
--/* Description: Transimtter data Flag head detect file  */
--/* Author:   				                            */
--/* Date:                                      */
--/*======================================================*/
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

use work.EPP_PACK.all;

entity FlagDet is
port (
    clk        	: in  std_logic;   
    nReset     	: in  std_logic;   
    SCLK   	   	: in  std_logic;  
    RxD        	: in  std_logic;
    FlagDetect 	: out std_logic;        -- Flag detected
    Abort      	: out std_logic);     
end entity;

architecture rtl of FlagDet is

signal ShiftReg 			: std_logic_vector(7 downto 0):=(others=>'0');
signal FlagSampleCnt  	:integer range 0 to 127:=0;
signal AbortSampleCnt 	:integer range 0 to 127:=0;
signal iRxD           	:std_logic:='1';
signal iFlagDetect	  	:std_logic:='1';
signal iAbort	  			:std_logic:='1';
begin 

iRxD<=ShiftReg(3);
--/**********************************************************************
--功能描述:  移位模块
--输　  入:  串行数据，
--输　  出:  移位寄存器结果
--作　  者:  
--最后修改:           
--***********************************************************************/	
process(nReset,clk)
begin
if nReset ='0' then
	ShiftReg			<=(others=>'0');
elsif clk'event and clk='1' then
    ShiftReg   	<= RxD & ShiftReg(7 downto 1);
end if;
end process;

FlagDetect  		<= iFlagDetect; 
Abort       		<= iAbort;
		
iFlagDetect 		<= '1' when (FlagSampleCnt  =77 or FlagSampleCnt =78) else '0' ;
iAbort      		<= '1' when (AbortSampleCnt =79 or AbortSampleCnt=80) else '0' ;

--/**********************************************************************
--功能描述:  帧头检测模块
--输　  入:  接收到的串行数据，波特率时钟
--输　  出:  计数器结果
--作　  者:  
--最后修改:            
--***********************************************************************/	
process(nReset,clk)
begin
if nReset='0' then
   FlagSampleCnt<=0;
   AbortSampleCnt<=0;
elsif clk'event and clk='1' then
	if SCLK = '1' then
		  if iRxD =StopBit then
			 FlagSampleCnt<=0;
		  elsif FlagSampleCnt = 127 then
			 FlagSampleCnt<=0;
		  else
			 FlagSampleCnt<=FlagSampleCnt+1;
		  end if;
		  if iRxD =StartBit or AbortSampleCnt > 100 then
			 AbortSampleCnt<=0;
		  else
			 AbortSampleCnt<=AbortSampleCnt+1;
		  end if;
	end if;
end if;
end process;


end rtl;
