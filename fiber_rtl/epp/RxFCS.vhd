--/*======================================================*/
--/*           Copyright(c)          */
--/*                 ALL RIGHTS RESERVED                  */
--/* Product: COMMON CONTROL                              */
--/* Filename: RXFCS.vhd                           		 */
--/* Description: Receiver data control file    			 */
--/* Author:   				                            */
--/* Date:                                       */
--/*======================================================*/
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.std_logic_unsigned.ALL;
USE ieee.std_logic_arith.ALL;

use work.EPP_PACK.all;

ENTITY RXFCS IS                                                                                                         -- 0= disable FCS
  PORT (
    clk        		: IN  STD_LOGIC;
    nReset     		: IN  STD_LOGIC;  
    SCLK	   			: IN  STD_LOGIC; 													--采样时钟									
    FlagDetect 		: in  STD_logic;                                      --帧标志检测到信号 from  FlagDet
    Abort	   		: in  STD_logic;                                      --接收串行总线上无数据标志，from FlagDe
    DRdy	   			: in  STD_logic;                                      --单字接收完成，from RXCON
    FErr	   			: in  STD_logic;                                      --接收帧错误。from RXCON
    RHR	   			: in  STD_logic_VECTOR(BYTE_WIDTH-1 DOWNTO 0);        --接收并行数据，from RXCON
    write      		: out STD_logic;                                      --接收FIFO写信号，to RxBuff		
	 RxBUSY	   		: out STD_logic;                                      --接收忙标志，not used
    EOF        		: out STD_logic;                                      --接收数据完成标志，to RxBuff	
    RXSTART	   		: out STD_logic;                                      --开始接收命令，to RXCON
    FCSERR	   		: out std_logic;                                      --接收CRC校验错误标志，to RxBuff
	 RxLengthERR		: out std_logic;                                      --接收帧错误标志，to RxBuff
	 FrameERR   		: out std_logic                                       --接收帧错误标志，to RxBuff
--	 RxValidLength   	: out std_logic_vector(RXFIFODEPTH-1 downto 0)        --接收有效数据长度， to RxBuff  
    );                                                                     
END ENTITY;

ARCHITECTURE rtl OF RXFCS IS
signal iRXSTART		:std_logic;															--开始接收命令
signal iEOF				:std_logic;															--接收完成标志
--shared variable cnt  :integer range 0 to DATABYTENUM+CRCBYTENUM+1 := 0;		--接收计数器
TYPE   STATES 			IS (idle, REV, Read,CRC_st,stop); 							--接收状态机
signal state	  		:states;
signal FCS_reg 		: STD_LOGIC_VECTOR(BYTE_WIDTH - 1 DOWNTO 0);				--CRC缓存数据寄存器
signal d_valid			: std_logic;
signal init				: std_logic;
signal iFCS_reg 		: STD_LOGIC_VECTOR(BYTE_WIDTH - 1 DOWNTO 0);				--CRC缓存数据寄存器
BEGIN
 
RXSTART		<= iRXSTART; 
RxBUSY		<= iRXSTART;
EOF			<= iEOF;
RxLengthERR	<= '0';
--/**********************************************************************
--功能描述:  串并转换状态跳转模块
--输　  入:  帧头检测到标志，串行总线空闲标志，字节接收完毕标志，帧格式错误标志，
--				串并转换后的并行数据
--输　  出:  接收缓存写信号，启动接收信号，串行数据接收完成标志，接收到有效数据长度，
--				接收各种错误标志
--作　  者:  
--最后修改:           
--***********************************************************************/	
process(nReset,clk)
--VARIABLE FCS_reg : STD_LOGIC_VECTOR(BYTE_WIDTH-1 DOWNTO 0):=(others=>'0');
begin
if nReset='0' then 																			--复位情况下，所有状态命令清零
   state						<= idle;
   iEOF						<= '0' ;
--   FCS_reg  				<= (OTHERS => '0');
   iRXSTART 				<= '0';
--   cnt						:= 0;
   write						<= '0';
   FCSERR					<= '0';
--   RxLengthERR				<= '0';
   FrameERR	  				<= '0';
--   RxValidLength			<= (OTHERS => '0');
elsif rising_edge(clk) then
	if SCLK = '1' then
	   case state is
		 when  idle =>																			--空闲状态
		    iRXSTART 		<= '0';															--开始接收信号清零
--		    FCS_reg  		<= (OTHERS => '0');											--CRC数据寄存器清零
		    iEOF				<= '0' ;															--接收完成标志清零
--		    cnt				:= 0;																--接收计数器清零
		    if iRXSTART = '0' then															--在开始接收信号无效的情况下检测到帧标志
				if FlagDetect ='1' then
					iRXSTART <= '1';															--状态跳入接收状态REV，启动接收
					state 	<= REV;
				end if;
			end if;
			d_valid			<= '0';
			init				<= '1';
		 when REV =>																			--接收状态
			write				<='0';															--写信号清零
			IF (Abort = '1')  THEN 															--当串行数据总线上空闲时，状态跳转到CRC_st
				state   		<= CRC_st;														
				FrameERR<='0';
			elsIF (DRdy = '1') THEN															--当单字数据接收完毕后
				iEOF			<='0' ;
				if FErr ='1' then																--如果帧错误，则返回IDLE状态
					state		<=idle;
					FrameERR	<='1';															--帧错误标志有效
				else
					state		<= Read;															--如果没有帧错误，状态跳入读状态
					FrameERR	<='0';															--帧错误标志清零
				END IF;
		    end if;
			 d_valid			<= '0';
			 init			<= '0';
		 when CRC_st=>																			--CRC校验状态
			state				<=	stop	;														--状态到stop状态
			if iFCS_reg = RHR then											--如果CRC校验ok
				FCSERR		<='0';															--CRC错误标志清零
			else 
				FCSERR		<='1';															--如果CRC校验有误，则CRC错误标志有效
			end if;
			d_valid			<= '0';
			init			<= '0';
		 when Read=>																			--读状态
--			  FCS_reg  		<= nextCRC16_D8 (RHR(7 downto 0), FCS_reg );			--CRC校验
				d_valid			<= '1';
			  write		<= '1';															--写FIFO信号有效
--			  if cnt =(DATABYTENUM + CRCBYTENUM+1) then								--如果接收CRC数据完成，返回idle状态
--				state   		<= idle;
--			  else
--				cnt:=cnt + 1 ;
--			  end if;
			   state   	<= REV;	
				init		<= '0';	
				iFCS_reg <= FCS_reg;
		 when stop	=>																			--停止状态
		   d_valid			<= '0';
			init			<= '0';
--			FCSERR			<= '0';															--add   0506
--			if cnt = 0 then
--				iEOF			<='0' ;															--如果没有接收到有效数据，接收完标志无效，
--				RxLengthERR	<='0';																
--			elsif cnt <= (DATABYTENUM + CRCBYTENUM)  and cnt > CRCBYTENUM then--如果接收数据在有效数据范围之内，接收完成标志有效
--				iEOF			<='1' ;
--				RxValidLength	<= conv_std_logic_vector(cnt - 2 , RXFIFODEPTH);--锁存接收数据长度
--				RxLengthERR	<='0';
--			else
--				iEOF			<='0' ;															--如果接收帧超过最大帧长，则帧错误标志有效
--				RxLengthERR	<='1';
--			end if;
			iEOF				<='1' ;
			state 			<=idle;
		 when others=>null;  
	   end case;
	end if;
end if;     
end process; 



CRC: crc16_32
	port map
	(
   crc				=> FCS_reg,
   d					=> RHR,
   calc				=> '1',
   init				=> init,
   d_valid			=> d_valid,
   clk				=> clk,
   reset				=> init
   );


END rtl;
