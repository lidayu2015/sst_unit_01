// File ARQ.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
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
///* Filename: ARQ.vhd           	                		 */
///* Description: Transimtter data start and stop file    */
///* Author:   				                            */
///* Date:                                      */
///*======================================================*/
// no timescale needed
`include "epp_define.vh"
module ARQ(
input wire CLK,
input wire Data_CLK,
input wire nReset,
input wire TXCLK,
input wire TxCMD,
input wire TxFIFOEmpty,
input wire TXFrame,
output wire TxDone,
output wire TxEnable,
output wire TXDataQuest
);

//发送命令
//发送FIFO空状态，from TxBuff
//应答帧请求信号，from RxBuff
//发送完成信号，to top
//发送开始信号，to TxBuff
//发送数据请求，

localparam  [1:0] IDLE = 0,
  TxDataFrameSts = 1,
  BufSts = 2,
  TxDataFrameBufSts = 3;

reg [1:0] p_state; 
reg [1:0] n_state;
reg TxDataFrameQuest;  //发送数据帧请求
reg iTxStart;  //发送命令
reg TxRequestRst;  //重发请求复位信号
reg TxFrameDelay;  //发送帧状态延时信号
reg TxFrameDelayCounterEn;  //发送帧状态延时计数器计数使能
//wire iReReadEn;  //重读FIFO数据信号
reg iTxDone;  //发送完成信号
reg [1:0] TxDone_syn;  //发送完成信号
//signal	TxDataFrameQuest_Approved	:	std_logic;							--发送数据有效信号
reg iTxCmd = 1'b0; 
reg iTxCmd1 = 1'b0; 
reg iTxCmd2 = 1'b0;
reg [2:0] iTxCmdShift;

  assign TxEnable = iTxStart;
  assign TXDataQuest = TxDataFrameQuest;
  ///**********************************************************************
  //功能描述:  跨时钟域信号处理
  //输　  入:  发送命令
  //输　  出:  发送请求允许信号
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	  
  always @(negedge nReset or posedge CLK) begin
    if((nReset == 1'b0)) begin
      iTxCmd <= 1'b0;
      iTxCmd1 <= 1'b0;
    end else begin
      iTxCmd2 <= iTxCmd1;
      iTxCmd1 <= TxCMD;
      iTxCmd <= iTxCmdShift[2];
      if(iTxCmd2 == 1'b0) begin
        iTxCmdShift <= {3{1'b0}};
      end
      else begin
        iTxCmdShift <= {iTxCmdShift[1:0],iTxCmd2};
      end
    end
  end

  assign TxDone = TxDone_syn[1];
  always @(posedge Data_CLK or negedge nReset) begin
    if((nReset == 1'b0)) begin
      TxDone_syn <= 2'b00;
    end else begin
      TxDone_syn <= {TxDone_syn[0],iTxDone};
    end
  end

  ///**********************************************************************
  //功能描述:  发送器空闲标志产生模块
  //输　  入:  发送控制状态，发送数据请求标志
  //输　  出:  发送器空闲标志
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  always @(negedge nReset or posedge CLK) begin
    if((nReset == 1'b0)) begin
      iTxDone <= 1'b0;
    end else begin
      if((p_state == IDLE)) begin
        //当ARQ状态机空闲时，发送完标志位置位
        iTxDone <= 1'b1;
      end
      else if((TxDataFrameQuest == 1'b1)) begin
        //当发送数据请求有效时，发送完成标志清零
        iTxDone <= 1'b0;
      end
    end
  end

  ///**********************************************************************
  //功能描述:  发送状态转移模块
  //输　  入:  波特率时钟
  //输　  出:  状态转移输出
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  always @(negedge nReset or posedge CLK) begin
    if((nReset == 1'b0)) begin
      p_state <= IDLE;
      //复位信号有效时，状态跳转到空闲
      //		TxDone		<=		'0';
    end else begin
      //		TxDone		<=		iTxDone;							
      if((TXCLK == 1'b1)) begin
        //状态跳转，跳转时钟为波特率时钟
        p_state <= n_state;
      end
    end
  end

  ///**********************************************************************
  //功能描述:  发送总状态机
  //输　  入:  发送请求标志，延时信号
  //输　  出:  启动发送命令，启动延时计数器命令，发送请求复位命令
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  always @(p_state, TxDataFrameQuest, TxFrameDelay, TXFrame, TxFIFOEmpty) begin
    case(p_state)
    IDLE : begin
      //空闲状态				
      TxFrameDelayCounterEn <= 1'b0;
      //发送帧标志延时计数器使能信号清零
      TxRequestRst <= 1'b0;
      //发送请求复位信号清零
      iTxStart <= 1'b0;
      //发送命令清零
      if((TxDataFrameQuest == 1'b1)) begin
        //数据发送请求有效情况下，状态跳转到TxDataFrameBufSts
        n_state <= TxDataFrameBufSts;
      end
      else begin
        n_state <= IDLE;
      end
    end
    TxDataFrameBufSts : begin
      TxFrameDelayCounterEn <= 1'b0;
      //发送帧标志延时计数器使能信号清零
      TxRequestRst <= 1'b0;
      //发送请求复位信号清零
      iTxStart <= 1'b1;
      //发送数据命令有效
      n_state <= TxDataFrameSts;
      //跳转到TxDataFrameSts
    end
    TxDataFrameSts : begin
      TxFrameDelayCounterEn <= TxFIFOEmpty & ( ~TXFrame);
      //当数据发送完成后计时开始
      TxRequestRst <= 1'b0;
      iTxStart <= 1'b0;
      if((TxFrameDelay == 1'b1)) begin
        //数据发送完成后跳转到WaitResponseSts
        n_state <= BufSts;
      end
      else begin
        n_state <= TxDataFrameSts;
      end
    end
    BufSts : begin
      //重发状态				
      TxFrameDelayCounterEn <= 1'b0;
      //发送帧标志延时计数器使能信号清零
      TxRequestRst <= 1'b1;
      //发送请求复位信号清零
      iTxStart <= 1'b0;
      //发送命令清零
      n_state <= IDLE;
      //状态跳转到RepeatTxSts
    end
    default : begin
    end
    endcase
  end

  ///**********************************************************************
  //功能描述:  发送帧延时计数器
  //输　  入:  波特率时钟，启动延时计数器命令
  //输　  出:  延时信号
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  reg [31:0] Counter;       
  always @(negedge nReset or posedge CLK) begin : P1
    
    if((nReset == 1'b0)) begin
      Counter = 0;
      TxFrameDelay <= 1'b0;
    end else begin
      if((TXCLK == 1'b1)) begin
        if((TxFrameDelayCounterEn == 1'b0)) begin
          Counter = 0;
          TxFrameDelay <= 1'b0;
        end
        else if((Counter == 9)) begin
          Counter = 0;
          TxFrameDelay <= 1'b1;
        end
        else begin
          Counter = Counter + 1;
          TxFrameDelay <= 1'b0;
        end
      end
    end
  end

  ///**********************************************************************
  //功能描述:  发送数据请求信号处理
  //输　  入:  发送请求复位信号，发送命令，发送缓存空标志，发送请求信号
  //输　  出:  发送请求允许信号
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	  
  always @(negedge nReset or posedge CLK) begin
    if((nReset == 1'b0)) begin
      TxDataFrameQuest <= 1'b0;
    end else begin
      if((TxRequestRst == 1'b1)) begin
        TxDataFrameQuest <= 1'b0;
      end
      else if((iTxCmd == 1'b1 && TxFIFOEmpty == 1'b0 && TxDataFrameQuest == 1'b0)) begin
        TxDataFrameQuest <= 1'b1;
      end
    end
  end

    ///**********************************************************************
  //功能描述:  发送数据请求允许信号处理
  //输　  入:  启动发送命令，发送命令，发送缓存空标志，发送请求信号
  //输　  出:  发送请求允许信号
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	 
  //process(nReset , CLK)
  //begin
  //	if (nReset = '0')	then
  //		TxDataFrameQuest_Approved		<=	'0';
  //	elsif	(CLK'event and CLK = '1')	then
  //		if (iTxStart	=	'1')	then
  //			TxDataFrameQuest_Approved	<=	'0';
  //		elsif	(TxCMD =	'1' and TxFIFOEmpty = '0' and TxDataFrameQuest = '0')	then
  //			TxDataFrameQuest_Approved	<=	'1';
  //		end if;
  //	end if;
  //end process;

endmodule
