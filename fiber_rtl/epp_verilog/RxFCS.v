// File RxFCS.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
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
///*           Copyright(c)          */
///*                 ALL RIGHTS RESERVED                  */
///* Product: COMMON CONTROL                              */
///* Filename: RXFCS.vhd                           		 */
///* Description: Receiver data control file    			 */
///* Author:   				                            */
///* Date:                                       */
///*======================================================*/
// no timescale needed
//采样时钟									
//帧标志检测到信号 from  FlagDet
//接收串行总线上无数据标志，from FlagDe
//单字接收完成，from RXCON
//接收帧错误。from RXCON
//接收并行数据，from RXCON
//接收FIFO写信号，to RxBuff		
//接收忙标志，not used
//接收数据完成标志，to RxBuff	
//开始接收命令，to RXCON
//接收CRC校验错误标志，to RxBuff
//接收帧错误标志，to RxBuff
//接收帧错误标志，to RxBuff
//	 RxValidLength   	: out std_logic_vector(RXFIFODEPTH-1 downto 0)        --接收有效数据长度， to RxBuff  
`include "epp_define.vh"
module RXFCS(
input wire CLK,
input wire nReset,
input wire SCLK,
input wire FlagDetect,
input wire Abort,
input wire DRdy,
input wire FErr,
input wire [BYTE_WIDTH - 1:0] RHR,
output reg write,
output wire RxBUSY,
output wire EOF,
output wire RXSTART,
output reg FCSERR,
output wire RxLengthERR,
output reg FrameERR
);

reg iRXSTART;  //开始接收命令
reg iEOF;  //接收完成标志
//shared variable cnt  :integer range 0 to DATABYTENUM+CRCBYTENUM+1 := 0;		--接收计数器
localparam [2:0]
  idle = 0,
  REV = 1,
  Read = 2,
  CRC_st = 3,
  stop = 4;
  //接收状态机
reg [2:0] state;
wire [BYTE_WIDTH - 1:0] FCS_reg;  //CRC缓存数据寄存器
reg d_valid;
reg init;
reg [BYTE_WIDTH - 1:0] iFCS_reg;  //CRC缓存数据寄存器

  assign RXSTART = iRXSTART;
  assign RxBUSY = iRXSTART;
  assign EOF = iEOF;
  assign RxLengthERR = 1'b0;
  ///**********************************************************************
  //功能描述:  串并转换状态跳转模块
  //输　  入:  帧头检测到标志，串行总线空闲标志，字节接收完毕标志，帧格式错误标志，
  //				串并转换后的并行数据
  //输　  出:  接收缓存写信号，启动接收信号，串行数据接收完成标志，接收到有效数据长度，
  //				接收各种错误标志
  //作　  者:  
  //最后修改:           
  //***********************************************************************/	
  always @(negedge nReset or posedge CLK) begin 
    if(nReset == 1'b0) begin
      //复位情况下，所有状态命令清零
      state <= idle;
      iEOF <= 1'b0;
      iRXSTART <= 1'b0;
      //   cnt						:= 0;
      write <= 1'b0;
      FCSERR <= 1'b0;
      //   RxLengthERR				<= '0';
      FrameERR <= 1'b0;
      //   RxValidLength			<= (OTHERS => '0');
    end else begin
      if(SCLK == 1'b1) begin
        case(state)
        idle : begin
          //空闲状态
          iRXSTART <= 1'b0;
          //开始接收信号清零
          iEOF <= 1'b0;
          //接收完成标志清零
          //		    cnt				:= 0;																--接收计数器清零
          if(iRXSTART == 1'b0) begin
            //在开始接收信号无效的情况下检测到帧标志
            if(FlagDetect == 1'b1) begin
              iRXSTART <= 1'b1;
              //状态跳入接收状态REV，启动接收
              state <= REV;
            end
          end
          d_valid <= 1'b0;
          init <= 1'b1;
        end
        REV : begin
          //接收状态
          write <= 1'b0;
          //写信号清零
          if((Abort == 1'b1)) begin
            //当串行数据总线上空闲时，状态跳转到CRC_st
            state <= CRC_st;
            FrameERR <= 1'b0;
          end
          else if((DRdy == 1'b1)) begin
            //当单字数据接收完毕后
            iEOF <= 1'b0;
            if(FErr == 1'b1) begin
              //如果帧错误，则返回IDLE状态
              state <= idle;
              FrameERR <= 1'b1;
              //帧错误标志有效
            end
            else begin
              state <= Read;
              //如果没有帧错误，状态跳入读状态
              FrameERR <= 1'b0;
              //帧错误标志清零
            end
          end
          d_valid <= 1'b0;
          init <= 1'b0;
        end
        CRC_st : begin
          //CRC校验状态
          state <= stop;
          //状态到stop状态
          if(iFCS_reg == RHR) begin
            //如果CRC校验ok
            FCSERR <= 1'b0;
            //CRC错误标志清零
          end
          else begin
            FCSERR <= 1'b1;
            //如果CRC校验有误，则CRC错误标志有效
          end
          d_valid <= 1'b0;
          init <= 1'b0;
        end
        Read : begin
          //读状态
          d_valid <= 1'b1;
          write <= 1'b1;
          //写FIFO信号有效
          //			  if cnt =(DATABYTENUM + CRCBYTENUM+1) then								--如果接收CRC数据完成，返回idle状态
          //				state   		<= idle;
          //			  else
          //				cnt:=cnt + 1 ;
          //			  end if;
          state <= REV;
          init <= 1'b0;
          iFCS_reg <= FCS_reg;
        end
        stop : begin
          //停止状态
          d_valid <= 1'b0;
          init <= 1'b0;
          //			FCSERR			<= '0';															--add   0506
          //			if cnt = 0 then
          //				iEOF			<='0' ;															--如果没有接收到有效数据，接收完标志无效，
          //				RxLengthERR	<='0';																
          //			elsif cnt <= (DATABYTENUM + CRCBYTENUM)  and cnt > CRCBYTENUM then--如果接收数据在有效数据范围之内，接收完成标志有效
          //				iEOF			<='1' ;
          //				RxValidLength	<= conv_std_logic_vector(cnt - 2 , RXFIFODEPTH);--锁存接收数据长度
          //				RxLengthERR	<='0';
          //			else
          //				iEOF			<='0' ;															--如果接收帧超过最大帧长，则帧错误标志有效
          //				RxLengthERR	<='1';
          //			end if;
          iEOF <= 1'b1;
          state <= idle;
        end
        default : begin
        end
        endcase
      end
    end
  end
wire [31:0] crc_reg;
  crc16_32 CRC(
    .crc_reg(crc_reg),
    .crc(FCS_reg),
    .d(RHR),
    .calc(1'b1),
    .init(init),
    .d_valid(d_valid),
    .CLK(CLK),
    .reset(init));


endmodule
