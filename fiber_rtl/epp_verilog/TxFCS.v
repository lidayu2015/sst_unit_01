// File TxFCS.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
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
///*           Copyright(c)           */
///*                 ALL RIGHTS RESERVED                  */
///* Product: COMMON CONTROL                              */
///* Filename: TxFcs.vhd                           		 */
///* Description: Transimtter data Control file    	 	 */
///* Author:   				                            */
///* Date:                                       */
///*======================================================*/
// no timescale needed
`include "epp_define.vh"
module TxFcs(
input wire CLK,
input wire nReset,
input wire TXCLK,
input wire TxDataAvail,
output reg TXSTART,
output reg TXFrame,
input wire TSREMPTY,
output reg TXFIFORead,
output reg [BYTE_WIDTH - 1:0] TSR,
input wire [BYTE_WIDTH - 1:0] TXFIFOQ
);

//波特率时钟   
//发送数据有效标志， from TxBuff
//发送帧标志请求， to ARQ
//开始发送信号，to TXCON
//发送控制器数据发送完毕标志，from TXCON
//发送FIFO读信号，to TxBuff
//发送数据， to TXCON


//发送数据， from TxBuff               
localparam IDLE = 0,
  TXEN = 1,
  READ = 2,
  TXRUN = 3,
  DELAY1 = 4,
  DELAY2 = 5,
  TXEND = 6,
  TXCRC1 = 7,
  TXCRC2 = 8,
  TXWait1 = 9,
  TXWait2 = 10,
  TXWait3 = 11,
  TXWait4 = 12;

reg [3:0] State;
wire [BYTE_WIDTH - 1:0] FCS_reg;
reg Timing;
reg CounternRst;
reg init;
reg d_valid;

  always @(posedge CLK or negedge nReset) begin
    if((nReset == 1'b0)) begin
      State <= IDLE;
      TSR <= {((BYTE_WIDTH - 1)-(0)+1){1'b0}};
      TXSTART <= 1'b0;
      TXFIFORead <= 1'b0;
      TXFrame <= 1'b0;
      CounternRst <= 1'b0;
    end else begin
      TXSTART <= 1'b0;
      //开始发送信号无效
      TXFIFORead <= 1'b0;
      //发送FIFO读信号无效
      CounternRst <= 1'b0;
      //发送计数器复位无效
      case(State)
      IDLE : begin
        //空闲状态
        if(TXCLK == 1'b1) begin
          if((TxDataAvail == 1'b1)) begin
            //如果发送数据有效，则跳转到READ
            State <= READ;
          end
          else begin
            State <= IDLE;
          end
        end
        TXFrame <= 1'b0;
        //发送帧标志信号无效
      end
      READ : begin
        //读状态
        State <= TXEN;
        //状态跳转到TXEN
        TXFIFORead <= 1'b1;
        //读FIFO信号有效
      end
      TXEN : begin
        //发送开始状态
        State <= DELAY1;
        //跳转到DELAY1
      end
      DELAY1 : begin
        //缓冲状态
        TXSTART <= 1'b1;
        //开始发送信号有效
        TXFrame <= 1'b1;
        //帧标志发送信号有效
        State <= DELAY2;
        //状态跳转到DELAY2
      end
      DELAY2 : begin
        //缓冲状态
        TXSTART <= 1'b1;
        //开始发送信号有效
        TXFrame <= 1'b1;
        //帧标志发送信号有
        State <= TXRUN;
        //状态跳转到TXRUN
        TSR <= TXFIFOQ;
        //并行数据送给TXCON模块
      end
      TXRUN : begin
        //发送状态
        if((TSREMPTY == 1'b1)) begin
          //如果发送单字完成，则跳转到TXEND
          State <= TXEND;
        end
        else begin
          State <= TXRUN;
          //如果发送未完成，继续发送
        end
        TXSTART <= 1'b1;
        //开始发送信号有效
      end
      TXEND : begin
        if((TxDataAvail == 1'b1)) begin
          //如果发送数据有效，则跳转到READ继续读取数据
          State <= READ;
        end
        else begin
          State <= TXCRC2;
          //如果全部数据发送完毕，则跳转到TXCRC1，发送CRC数据
        end
        //            when TXCRC1		=>													--CRC数据发送
        //					TSR <= x"00" & FCS_reg(15 downto 8);					--发送CRC数据
        //					TXSTART <= '1';												--开始发送信号有效
        //					State <= TXWait1;												--状态跳转到TXWait1
        //            when TXWait1    =>  												--缓冲状态
        //					if (TSREMPTY = '1') then    								--如果CRC发送完成则跳转到TXWait3
        //						State <= TXWait3;
        //					else
        //						State <= TXWait1;
        //					end if;
        //					TXSTART   <= '1';
        //            when TXWait3    =>  												--发送第二个CRC数据
        //					State <= TXCRC2;						
      end
      TXCRC2 : begin
        TSR <= FCS_reg;
        //发送CRC数据
        TXSTART <= 1'b1;
        //开始发送信号有效
        State <= TXWait2;
        //状态跳转到TXWait2
      end
      TXWait2 : begin
        if((TSREMPTY == 1'b1)) begin
          //如果CRC发送完成则跳转到TXWait4
          State <= TXWait4;
        end
        else begin
          State <= TXWait2;
        end
        TXSTART <= 1'b1;
      end
      TXWait4 : begin
        //缓冲状态
        CounternRst <= 1'b1;
        //完成发送后计数器复位
        if(Timing == 1'b1) begin
          //如果延时完成，状态反馈IDLE
          State <= IDLE;
          TXFrame <= 1'b0;
        end
      end
      default : begin
        State <= IDLE;
      end
      endcase
    end
  end
wire [31:0] crc_reg;
  crc16_32 CRC(
    .crc_reg(crc_reg), 
    .crc(FCS_reg),
    .d(TXFIFOQ),
    .calc(1'b1),
    .init(init),
    .d_valid(d_valid),
    .CLK(CLK),
    .reset(init));

  ///**********************************************************************
  //功能描述:  校验模块
  //输　  入:  待发送的数据
  //输　  出:  校验数据
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  always @(negedge nReset or posedge CLK) begin : P2
    if((nReset == 1'b0)) begin
      init <= 1'b1;
      d_valid <= 1'b0;
    end else begin
      if(State == TXWait4) begin
        init <= 1'b1;
        d_valid <= 1'b0;
      end
      else if(State == DELAY1) begin
        init <= 1'b0;
        d_valid <= 1'b1;
      end
      else begin
        d_valid <= 1'b0;
      end
    end
  end

  ///**********************************************************************
  //功能描述:  延时模块
  //输　  入:  计数器复位信号
  //输　  出:  延时信号
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  always @(negedge nReset or posedge CLK) begin : P1
    reg [31:0] cnt;

    if((nReset == 1'b0)) begin
      cnt = 0;
      Timing <= 1'b0;
    end else begin
      if(TXCLK == 1'b1) begin
        if(CounternRst == 1'b0) begin
          Timing <= 1'b0;
          cnt = 0;
        end
        else if(cnt == 9) begin
          Timing <= 1'b1;
        end
        else begin
          cnt = cnt + 1;
        end
      end
    end
  end


endmodule
