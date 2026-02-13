--/*======================================================*/
--/*           Copyright(c)          */
--/*                 ALL RIGHTS RESERVED                  */
--/* Product: COMMON CONTROL                              */
--/* Filename: TXCON.vhd                           		 */
--/* Description: Transimtter data serialize file    	 	 */
--/* Author:   				                            */
--/* Date:                                       */
--/*======================================================*/
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

use work.EPP_PACK.all;

entity TXCON is
port   (  
		nReset			   : in   std_logic; 
		clk        			: in   std_logic;
		TXCLK 			   : in   std_logic;
		TXSTART  			: in   std_logic;
		TSR 					: in   std_logic_vector(BYTE_WIDTH - 1 downto 0);		
		TxD               : out  std_logic;
		TSREMPTY         	: out  std_logic
       );
end entity;

architecture rtl of TXCON is
signal iTxD					: std_logic;	    
signal iFinished  		: std_logic;          
type state_type 	is (IDLE, START, BIT0, BIT1, BIT2, BIT3, BIT4, BIT5, BIT6,
							BIT7, BIT8, BIT9, BIT10, BIT11, BIT12, BIT13, BIT14, BIT15, BITSTOP, BITSTART) ;
signal CState, NState	: state_type;

begin

TxD 		<=iTxD;
TSREMPTY <= iFinished;

--/**********************************************************************
--功能描述:  并串转换状态跳转模块
--输　  入:  波特率时钟
--输　  出:  跳转状态
--作　  者:  
--最后修改:            
--***********************************************************************/	
process (nReset, CLK)
begin
    if (nReset = '0') then
        CState <= IDLE;
    elsif (CLK'event and CLK='1') then
		if (TXCLK = '1') then   
			CState <= NState;
		end if;
    end if;
end process;

--/**********************************************************************
--功能描述:  并串转换状态机模块
--输　  入:  跳转状态
--输　  出:  串行发送数据
--作　  者:  
--最后修改:            
--***********************************************************************/	
process (CState, TXSTART, TSR)
begin
    NState      <= IDLE;
    iTxD       <= '1';
    case CState is
        when IDLE   =>  if (TXSTART = '1') then
                            NState <= START;
                        end if;
        when START  =>  iTxD  <= '0';
                        NState <= BIT0;
        when BIT0   =>  iTxD  <= TSR(0);
                        NState <= BIT1;
        when BIT1   =>  iTxD  <= TSR(1);
                        NState <= BIT2;
        when BIT2   =>  iTxD  <= TSR(2);
                        NState <= BIT3;
        when BIT3   =>  iTxD  <= TSR(3);
                        NState <= BIT4;
        when BIT4   =>  iTxD  <= TSR(4);
                        NState <= BIT5;
        when BIT5   =>  iTxD  <= TSR(5);
                        NState <= BIT6;
        when BIT6   =>  iTxD  <= TSR(6);
                        NState <= BIT7;
        when BIT7   =>  iTxD  <= TSR(7);
								NState <= BITSTOP;
        when BITSTOP=>  iTxD  <= StopBit;
                        NState <= BITSTART;
        when BITSTART=>  iTxD  <= StartBit;
                        NState <= BIT8;
        when BIT8   =>  iTxD  <= TSR(8);
                        NState <= BIT9;
        when BIT9  =>  iTxD  <= TSR(9);
                        NState <= BIT10;
        when BIT10  =>  iTxD  <= TSR(10);
                        NState <= BIT11;
	     when BIT11  =>  iTxD  <= TSR(11);
                        NState <= BIT12;
        when BIT12  =>  iTxD  <= TSR(12);
                        NState <= BIT13;
        when BIT13  =>  iTxD  <= TSR(13);
                        NState <= BIT14;
	     when BIT14  =>  iTxD  <= TSR(14);
                        NState <= BIT15;
	     when BIT15  =>  iTxD  <= TSR(15);
                        NState <= IDLE;
        when others =>  null;
    end case;
end process;

--/**********************************************************************
--功能描述:  并串转换完成标志输出模块
--输　  入:  跳转状态
--输　  出:  并串完成标志
--作　  者:  
--最后修改:            
--***********************************************************************/	
process (CLK, nReset)
variable iLast : std_logic;
begin
    if (nReset = '0') then
        iFinished <= '0';
        iLast := '0';
    elsif (CLK'event and CLK = '1') then
        iFinished <= '0';
        if (iLast = '0' and CState = IDLE) then
            iFinished <= '1';
        end if;

        if (CState = IDLE) then
            iLast := '1';
        else
            iLast := '0';
        end if;
    end if;
end process;

end rtl;