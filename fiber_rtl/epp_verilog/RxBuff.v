// File RxBuff.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
// vhd2vl settings:
//  * Verilog Module Declaration Style: 2001

// vhd2vl is Free (libre) Software:
//   Copyright (C) 2001-2023 Vincenzo Liguori - Ocean Logic Pty Ltd
//     http://www.ocean-logic.com
//   Modifications Copyright (C) 2006 Mark Gonzales - PMC Sierra Inc
//   Modifications (C) 2010 Shankar Giri
//   Modifications Copyright (C) 2002-2023 Larry Doolittle
//     http://doolittle.icarus.com/~larry/vhd2vl/
//   Modifications (C) 2017 Rodrigo A. Melo
//
//   vhd2vl comes with ABSOLUTELY NO WARRANTY.  Always check the resulting
//   Verilog for correctness, ideally with a formal verification tool.
//
//   You are welcome to redistribute vhd2vl under certain conditions.
//   See the license (GPLv2) file included with the source for details.

// The result of translation follows.  Its copyright status should be
// considered unchanged from the original VHDL.

///*======================================================*/
///*           Copyright(c)  Co., Ltd.          */
///*                 ALL RIGHTS RESERVED                  */
///* Product: COMMON CONTROL                              */
///* Filename: RxBuff.vhd                           		 */
///* Description: Receiver data buffer file    		 	 	 */
///* Author:   				                            */
///* Date:                                       */
///*======================================================*/
// no timescale needed
///**********************************************************************
//功能描述:  接收数据缓存模块
//输　  入:  模块时钟，复位，输入数据，读信号，写信号
//输　  出:  输出数据，缓存空标志，缓存使用深度
//作　  者:  
//最后修改:            
//***********************************************************************/
`include "epp_define.vh"
module RxBuff(
input wire CLK,
input wire nReset,
input wire Data_CLK,
input wire  RxERROR,
input wire read,
input wire write,
output reg [2 * BYTE_WIDTH - 1:0] Dout,
input wire [BYTE_WIDTH - 1:0] Din,
output wire Empty,
output wire [4 - 2:0] FIFOST,
output wire [4 - 1:0] FrameLength,
output reg RXrdy,
input wire EOF
);


//接收错误，from RXFCS			
//接收FIFO读信号，from top		 
//接收FIFO写信号，from RXFCS
//接收FIFO数据，to top
//接收FIFO数据，from RXFCS
//    Full          	: out std_logic;                                   	--接收FIFO满标志
//接收FIFO空标志，to top
//接收FIFO数据状态
//接收帧长度，to top 
//    RXWP		  			: in  std_logic;                                   	--接收数据写保护命令，from top
//接收数据成功标志，to top
//接收数据完成标志，form RXFCS
//    RxValidLength 	: in  std_logic_vector(RXFIFODEPTH - 1 downto 0)      --接收数据长度，	from  RXFCS



//constant FIFO_DEPTH 		: std_logic_vector(WIDTH-1 downto 0) := (others => '1');		--FIFO数据深度
parameter [2:0]
  IDLE_typ = 0,
  WRITE_typ = 1,
  READ_typ = 2,
  DELAY_typ = 3,
  ReadOnly_typ = 4,
  Stop_typ = 5;
  //接收FIFO状态
reg [2:0] p_state; 
//wire [2:0] n_state;
reg iwrite; 
//wire rd_i;  //接收FIFO读写信号
// wire [WIDTH - 1:0] Addr;  //接收FIFO地址
//wire [WIDTH - 1:0] iAddr;  //接收FIFO地址缓冲
//wire [4 - 1:0] RxFrameSize;  //接收帧长度
//wire [4 - 1:0] iFIFOUsed;  //接收帧长度
//wire LoadFrameSize;  //接收帧长度锁存信号
reg CountRst;  //接收数据计数器复位信号
//wire CountAddEn;  //接收数据计数器使能信号
wire [2 * BYTE_WIDTH - 1:0] iDout;  //数据缓冲
// wire iOverFlow;  //数据被覆盖标志
wire [WIDTH - 1:0] iRxValidLength;  //接收数据有效长度
//type 	 RAM is array (integer range <>) of std_logic_vector(BYTE_WIDTH - 1 downto 0);--接收存储数据单元
//signal data : RAM(0 to (2** WIDTH-1) ) := (others => "0000000000000000"); 
//signal iACKRequest_SHF	: std_logic_vector(1 downto 0);										--接收FIFO应答请求缓存
//signal iACKRequest 		: std_logic;																--接收FIFO应答请求
reg iwrite1;
reg iRxrdy;  //接收FIFO应答请求
reg iRxrdy1; reg iRxrdy2;  //接收成功信号         
reg [2:0] iRxrdyShift;
wire iEmpty; reg iread;
reg [1:0] read_syn;
wire [2:0] FIFOUsed;
wire [3:0] WriteFIFOLen;
reg [BYTE_WIDTH - 1:0] iDin;

wire wrempty;
 RX_FIFO_EPP U10(
    .aclr(CountRst),
    .data(iDin),
    .rdclk(Data_CLK),
    .rdreq(read),
    .wrclk(CLK),
    .wrreq(iwrite),
    .q(iDout),
    .rdempty(Empty),
    .rdusedw(FIFOUsed),
    .wrempty(wrempty),
    .wrusedw(WriteFIFOLen));
  assign FIFOST = FIFOUsed;
  //iFIFOUsed	<= '0' & FIFOUsed;
  assign iEmpty = WriteFIFOLen == 4'b0010 ? 1'b1 : 1'b0;
  always @(posedge CLK or negedge nReset) begin
    if((nReset == 1'b0)) begin
      read_syn <= 2'b00;
    end else begin
      read_syn <= {read_syn[0],read};
    end
  end


  always @(posedge Data_CLK or negedge nReset) begin
    if(nReset == 1'b0) begin
      RXrdy <= 1'b0;
      iRxrdyShift <= {3{1'b0}};
    end else begin
      RXrdy <= iRxrdyShift[2];
      iRxrdy2 <= iRxrdy1;
      iRxrdy1 <= iRxrdy;
      if(iRxrdy2 == 1'b0) begin
        iRxrdyShift <= {3{1'b0}};
      end
      else begin
        iRxrdyShift <= {iRxrdyShift[1:0],iRxrdy2};
      end
    end
  end

  ///**********************************************************************
  //功能描述:  接收缓存写信号与接收成功信号寄存
  //输　  入:  写信号，接收成功信号
  //输　  出:  写信号，接收成功信号
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  always @(posedge CLK or negedge nReset) begin
    if(nReset == 1'b0) begin
      iwrite <= 1'b0;
      iwrite1 <= 1'b0;
      iDin <= {((BYTE_WIDTH - 1)-(0)+1){1'b0}};
    end else begin
      iwrite <= iwrite1;
      iwrite1 <= write;
      iDin <= Din;
    end
  end

  ///**********************************************************************
  //功能描述:  接收缓存数据读取处理
  //输　  入:  读信号，接收缓存输出数据
  //输　  出:  读信号，接收缓存输出数据
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  always @(posedge Data_CLK or negedge nReset) begin
    if(nReset == 1'b0) begin
      Dout <= {((2 * BYTE_WIDTH - 1)-(0)+1){1'b0}};
      iread <= 1'b0;
      //	RXrdy  	<= '0';
    end else begin
      //	RXrdy    <= iRxrdy;		--原来是有3次时钟的延时
      iread <= read;
      if(iread == 1'b1) begin
        Dout <= iDout;
      end
      else begin
        Dout <= {((2 * BYTE_WIDTH - 1)-(0)+1){1'b0}};
      end
    end
  end

  //FrameLength	<= RxFrameSize;
  ///**********************************************************************
  //功能描述:  接收数据有效长度锁存
  //输　  入:  锁存信号，接收数据有长度
  //输　  出:  接收数据有效长度
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  //process (CLK, nReset)
  //begin  
  //if nReset = '0' then 
  //	RxFrameSize		 	<= (others => '0');
  //	iRxValidLength  	<= (others => '0');
  //elsif CLK'event and CLK = '1' then
  //	if LoadFrameSize = '1' then
  //		RxFrameSize 	<= WriteFIFOLen - CRCBYTENUM;
  //		iRxValidLength <=  RxValidLength;
  //	end if;
  //end if;
  //end process;
  ///**********************************************************************
  //功能描述:  接收缓存接收状态机
  //输　  入:  接收缓存写信号，接收串行数据完成标志，接收数据有效长度，接收缓存空标志
  //输　  出:  接收数据成功标志，数据长度锁存信号，缓存复位信号
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  always @(posedge CLK or negedge nReset) begin
    if(nReset == 1'b0) begin
      p_state <= IDLE_typ;
      iRxrdy <= 1'b0;
      //接收陈功状态清零
      //	LoadFrameSize 	<= '0';									--锁存接收帧长度无效
      CountRst <= 1'b0;
      //地址计数器复位无效	
    end else begin
      case(p_state)
      IDLE_typ : begin
        //空闲状态
        iRxrdy <= 1'b0;
        //接收陈功状态清零
        //			LoadFrameSize 	<= '0';									--锁存接收帧长度无效	
        if(iwrite1 == 1'b1) begin
          //如果写信号到来，状态跳转到WRITE_typ
          p_state <= WRITE_typ;
          CountRst <= 1'b0;
          //地址计数器复位无效
        end
        else begin
          p_state <= IDLE_typ;
          CountRst <= 1'b1;
          //地址计数器复位有效
        end
      end
      WRITE_typ : begin
        //写FIFO状态
        if((EOF == 1'b1)) begin
          //如果接收完成
          if( RxERROR == 1'b0) begin
            //并且无错误，接受成功标志位有效
            iRxrdy <= 1'b1;
            p_state <= ReadOnly_typ;
            //状态跳转到READ_typ
            //					LoadFrameSize <= '1';							--锁存接收数据长度
          end
          else begin
            iRxrdy <= 1'b0;
            //如果接受完成，但发现有错误
            p_state <= IDLE_typ;
            //接收成功标志清零，状态跳转回IDLE_typ
            //					LoadFrameSize <= '0';							--锁存接收数据长度无效
          end
          CountRst <= 1'b0;
          //如果接收完成，计数器复位
        end
        else begin
          if( RxERROR == 1'b0) begin
            //并且无错误，接受成功标志位有效
            iRxrdy <= 1'b0;
            //如果接受未完成，继续接收
            p_state <= WRITE_typ;
            //					LoadFrameSize <= '0';
            CountRst <= 1'b0;
          end
          else begin
            iRxrdy <= 1'b0;
            //如果接受完成，但发现有错误
            p_state <= IDLE_typ;
            //接收成功标志清零，状态跳转回IDLE_typ
            //					LoadFrameSize <= '0';							--锁存接收数据长度无效
            CountRst <= 1'b1;
          end
        end
        //		WHEN DELAY_typ =>
        //			iRxrdy   		<= '0';									
        //			p_state  		<= READ_typ;							--状态跳转到READ_typ
        //			LoadFrameSize 	<= '0';									--锁存接收数据长度
        //			CountRst    	<= '0';
        //		WHEN READ_typ =>												--读FIFO状态
        //			LoadFrameSize 	<= '0';									--鏁版嵁闀垮害閿佸瓨淇″彿鏃犳晥
        //			if iRxValidLength = RxFrameSize then
        //				p_state  	<= ReadOnly_typ;
        //				CountRst		<=	'0';
        //				iRxrdy		<=	'1';									--鏁版嵁鎺ユ敹鎴愬姛鏍囧織鏈夋晥
        //			else
        //				p_state  	<= IDLE_typ;
        //				CountRst		<=	'1';
        //				iRxrdy		<=	'0';
        //			end if;			
      end
      ReadOnly_typ : begin
        //只读状态
        //			LoadFrameSize 	<= '0';																	--******************************--
        if(WriteFIFOLen == CRCBYTENUM) begin
          //如果读完数据，跳转回IDLE_typ，复位计数器
          CountRst <= 1'b1;
        end
        else begin
          //如果未读完，继续停在只读状态
          CountRst <= 1'b0;
          //******************************--
        end
        if(write == 1'b1) begin
          p_state <= WRITE_typ;
          iRxrdy <= 1'b0;
          CountRst <= 1'b1;
        end
        else if(iEmpty == 1'b1) begin
          p_state <= IDLE_typ;
          iRxrdy <= 1'b0;
          CountRst <= 1'b1;
        end
        else if(read_syn[1] == 1'b1) begin
          p_state <= ReadOnly_typ;
          iRxrdy <= 1'b0;
          //*****濡傛灉鏄疍SP璇诲彇锛屾浣嶉渶缁欌€鈥*--
          CountRst <= 1'b0;
          //			else	
          //				p_state  <= ReadOnly_typ;
          //				iRxrdy  	<= '1';									--*****如果是DSP读取，此位需给‘1’**--
          //				CountRst <= '0';
        end
        //		when Stop_typ =>
        //			LoadFrameSize 	<= '0';	
        //			IF WriteFIFOLen = CRCBYTENUM THEN							--如果读完数据，跳转回IDLE_typ，复位计数器
        //				CountRst <= '1';
        //			ELSE														--如果未读完，继续停在只读状态
        //				CountRst <= '0';									--******************************--
        //			END IF;	
        //			if write = '1' then
        //				p_state  <= WRITE_typ;
        //				iRxrdy  	<= '0';
        //				CountRst <= '1';
        //			elsif iEmpty = '1' then
        //				p_state  <= IDLE_typ;
        //				iRxrdy  	<= '0';
        //				CountRst <= '1';
        //			else
        //				p_state  <= Stop_typ;
        //				iRxrdy  	<= '0';									--*****濡傛灉鏄疍SP璇诲彇锛屾浣嶉渶缁欌€鈥*--
        //				CountRst <= '0';				
        //			end if;
      end
      default : begin
      end
      endcase
    end
  end


endmodule
