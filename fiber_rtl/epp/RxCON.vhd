--/*======================================================*/
--/*           Copyright(c)          */
--/*                 ALL RIGHTS RESERVED                  */
--/* Product: COMMON CONTROL                              */
--/* Filename: RXCON.vhd                           		 */
--/* Description: Receiver data deserialize file    		 */
--/* Author:   				                            */
--/* Date:                                       */
--/*======================================================*/
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

use work.EPP_PACK.all;

entity RXCON is
port   (  
		clk        			: in   std_logic;
		nReset			   : in   std_logic;  
		SCLK					: in   std_logic;  
		RXSTART				: in   std_logic;												--开始接收信号，from RXFCS  
		RxD               : in   std_logic;                                  --接收串行数据输入， from top
		DRdy 	            : out  Std_Logic;                                  --接收单字完成标志， to RXFCS
		FErr  			   : out  Std_Logic;                                  --接收帧错误， to RXFCS
		RHR					: out  std_logic_vector(BYTE_WIDTH-1 downto 0)     --接收并行数据，to RXFCS
       );
end entity;

architecture rtl of RXCON is
type 	 RxStates is (IDLE,S1,S2,S3,S4,S5,S6,S7,Start,P1,P2,P3,P4);
Signal RxST 		: RxStates;
type 	 SampleSt is (IDLE,S1,S2,S3,S4,S5,S6,S7,SS1,SS2,S8,S9,S10,S11,S12,S13,S14,S15);
Signal SapST 		: SampleSt;
signal sRxD		   :std_logic:='0';
signal SampleEnd  :std_logic:='0'; --接收数据结束
signal iRxD       :std_logic:='1';  --接收数据

begin

--/**********************************************************************
--功能描述:  串并转换状态跳转模块
--输　  入:  波特率时钟
--输　  出:  字节接收完成标志，帧格式错误标志，接收到的并行数据
--作　  者:  
--最后修改:            
--***********************************************************************/	
process (CLK, nReset)
variable 	cnt   	 : integer range 0 to BYTE_WIDTH+2:=0;
variable 	RXSHF 	 : std_logic_vector(BYTE_WIDTH-1 downto 0):=(others=>'0');
variable 	SampleSum : std_logic_vector(1 downto 0):=(others=>'0');
begin
if (nReset = '0') then																		--复位信号有效，所有命令状态无效
    RxST 					<= IDLE;
    RHR						<=(others=>'0');
    RXSHF 					:=(others=>'0');
    cnt 						:= 0;
    DRdy 					<='0';
	 SapST 					<=idle;
	 SampleSum				:="00";
	 SampleEnd				<='0';
	 sRxD						<='0';
	 iRxD    				<='1';
elsif (CLK'event and CLK = '1') then
if SCLK = '1' then
    iRxD<=RxD;
    case RxST is	
		when IDLE=>																				--空闲状态
			DRdy 				<='0' ;															--
		   FErr				<='0'; 
			cnt 				:=0;
			if RXSTART ='1' then																--如果启动接收信号有效，判断是否检测到起始位
				if iRxD=StartBit then														--如果检测到起始位，则状态跳转到S1，开始采样
					RxST		<=S1;	
				end if;
			end if;
		when S1=>																				--采样状态1
			if(iRxD=StartBit)then															--如果仍然采样到起始位，跳转到S2
				RxST			<=S2;
			else
				RxST			<=IDLE;															--如果采样到的不是起始位，跳转回IDLE
			end if;
		when S2=>																				--采样状态2
			if(iRxD=StartBit)then															--如果仍然采样到起始位，跳转到S3
				RxST			<=S3;                                              
			else                                                              
				RxST			<=IDLE;                                            --如果采样到的不是起始位，跳转回IDLE
			end if;
		when S3=>																				--采样状态3
			if(iRxD=StartBit)then                                             --如果仍然采样到起始位，跳转到S4
				RxST			<=S4;                                              
			 else                                                             
				RxST			<=IDLE;                                            --如果采样到的不是起始位，跳转回IDLE
			 end if;
		when S4=>RxST		<=S5;
		when S5=>RxST		<=S6;
		when S6=>RxST		<=S7;
		when S7=>RxST		<=Start;
		when Start =>
		   case SapST is																		--bit采样状态机
				when idle=>																		--idle状态，所有采样结果清零，
					SapST		<=S1;																--状态跳转到下一采样状态
					SampleSum:=(others=>'0');
					SampleEnd<='0';
				when S1=>SapST<=S2;															--状态跳转到下一采样状态
				when S2=>SapST<=S3;															--状态跳转到下一采样状态
				when S3=>SapST<=S4;															--状态跳转到下一采样状态
					SampleSum:=SampleSum+iRxD;												--中点采样3个点
				when S4=>SapST<=S5;															--状态跳转到下一采样状态
					SampleSum:=SampleSum+iRxD;                                  --中点采样3个点
				when S5=>SapST<=S6;															--状态跳转到下一采样状态
					SampleSum:=SampleSum+iRxD;                                  --中点采样3个点
				when S6=>SapST<=S7;															--状态跳转到下一采样状态
				    sRxD<=SampleSum(1);														--去3点之和的第二位作为采样到的有效数据											
				when S7=>SapST<=IDLE;														--状态跳转到IDLE
					SampleEnd<='1';															--单bit采样结束
				when others=>SapST <=idle;
			end case;
		    if SampleEnd = '1' then														--如果采样完成，
				if cnt=(BYTE_WIDTH-1+2) then												--如果整个字采样完成，状态跳转到P1
				   RxST 		<= P1;
				else																				--如果整个字未采样完成，继续采样
				   cnt :=cnt + 1;
				end if;
				if cnt = 9 then																--如果采样的地9个bit不是停止位，则接收帧错误有效
					if sRXD = not StopBit then
						FErr 	<= '1';
					end if;
				end if;
				if cnt = 10 then
					if sRXD = not StartBit then											--如果采样的第10个bit不是起始位，则接收帧错误有效
						FErr 	<= '1';
					end if;
				end if;	
				if cnt = 9 or cnt = 10 then												--将采样到的有效数据放入移位寄存器总
					null;
				else
					RXSHF 	:= sRxD & RXSHF(BYTE_WIDTH-1 downto 1);
				end if;
			 end if;
		when P1 =>RxST<=P2;																	--P1状态，直接跳转到P2
--			if iRxD = not StopBit then
--			   FErr<='1' ;
--			end if;
		when P2 =>RxST<=P3;																	--P2状态，直接跳转到P3
			if iRxD = not StopBit then														--如果接收到的不是停止位，则接收帧错误标志有效
			   FErr			<='1' ;
			end if;
		when P3 =>RxST<=P4;																	--P3状态，直接跳转到P4
			if iRxD = not StopBit then														--如果接收到的不是位，则接收帧错误标志有效
			   FErr			<='1' ;
			end if;
			RHR  <= RXSHF;																		--接收数据放入输出接口
		when P4 =>RxST		<=idle;															--P4状态，直接跳转到idle
			if iRxD = not StopBit then														--如果接收到的不是位，则接收帧错误标志有效
			   FErr			<='1' ;
			end if;
			DRdy<='1' ;																			--单字节接收完成标志有效
		when others =>RxST<= IDLE;
	end case;
  end if;
end if;
end process;

end rtl;
