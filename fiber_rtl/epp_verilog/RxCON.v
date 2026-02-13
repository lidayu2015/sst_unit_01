// File RxCON.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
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
///* Filename: RXCON.vhd                           		 */
///* Description: Receiver data deserialize file    		 */
///* Author:   				                            */
///* Date:                                       */
///*======================================================*/
// no timescale needed
`include "epp_define.vh"
module RXCON(
input wire CLK,
input wire nReset,
input wire SCLK,
input wire RXSTART,
input wire RxD,
output reg DRdy,
output reg FErr,
output reg [BYTE_WIDTH - 1:0] RHR
);

//开始接收信号，from RXFCS  
//接收串行数据输入， from top
//接收单字完成标志， to RXFCS
//接收帧错误， to RXFCS
//接收并行数据，to RXFCS


localparam [3:0]
  RxStates_IDLE = 0,
  RxStates_S1 = 1,
  RxStates_S2 = 2,
  RxStates_S3 = 3,
  RxStates_S4 = 4,
  RxStates_S5 = 5,
  RxStates_S6 = 6,
  RxStates_S7 = 7,
  RxStates_Start = 8,
  RxStates_P1 = 9,
  RxStates_P2 = 10,
  RxStates_P3 = 11,
  RxStates_P4 = 12;

reg [3:0] RxST;
localparam [4:0]
  SampleSt_IDLE = 0,
  SampleSt_S1 = 1,
  SampleSt_S2 = 2,
  SampleSt_S3 = 3,
  SampleSt_S4 = 4,
  SampleSt_S5 = 5,
  SampleSt_S6 = 6,
  SampleSt_S7 = 7,
  SampleSt_SS1 = 8,
  SampleSt_SS2 = 9,
  SampleSt_S8 = 10,
  SampleSt_S9 = 11,
  SampleSt_S10 = 12,
  SampleSt_S11 = 13,
  SampleSt_S12 = 14,
  SampleSt_S13 = 15,
  SampleSt_S14 = 16,
  SampleSt_S15 = 17;

reg [4:0] SapST;
reg sRXD ;
reg SampleEnd = 1'b0;
reg iRxD = 1'b1;
reg [31:0] cnt = 0;
reg [BYTE_WIDTH - 1:0] RXSHF = 1'b0;
reg [1:0] SampleSum = 1'b0;
  ///**********************************************************************
  //功能描述:  串并转换状态跳转模块
  //输　  入:  波特率时钟
  //输　  出:  字节接收完成标志，帧格式错误标志，接收到的并行数据
  //作　  者:  
  //最后修改:            
  //***********************************************************************/	
  always @(posedge CLK or negedge nReset) begin 
    if((nReset == 1'b0)) begin
      //复位信号有效，所有命令状态无效
      RxST <= RxStates_IDLE;
      RHR <= {((BYTE_WIDTH - 1)-(0)+1){1'b0}};
      RXSHF = {1{1'b0}};
      cnt = 0;
      DRdy <= 1'b0;
      SapST <= SampleSt_IDLE;
      SampleSum = 2'b00;
      SampleEnd <= 1'b0;
      sRXD <= 1'b0;
      iRxD <= 1'b1;
    end else begin
      if(SCLK == 1'b1) begin
        iRxD <= RxD;
        case(RxST)
        RxStates_IDLE : begin
          //空闲状态
          DRdy <= 1'b0;
          //
          FErr <= 1'b0;
          cnt = 0;
          if(RXSTART == 1'b1) begin
            //如果启动接收信号有效，判断是否检测到起始位
            if(iRxD == StartBit) begin
              //如果检测到起始位，则状态跳转到S1，开始采样
              RxST <= RxStates_S1;
            end
          end
        end
        RxStates_S1 : begin
          //采样状态1
          if((iRxD == StartBit)) begin
            //如果仍然采样到起始位，跳转到S2
            RxST <= RxStates_S2;
          end
          else begin
            RxST <= RxStates_IDLE;
            //如果采样到的不是起始位，跳转回IDLE
          end
        end
        RxStates_S2 : begin
          //采样状态2
          if((iRxD == StartBit)) begin
            //如果仍然采样到起始位，跳转到S3
            RxST <= RxStates_S3;
          end
          else begin
            RxST <= RxStates_IDLE;
            //如果采样到的不是起始位，跳转回IDLE
          end
        end
        RxStates_S3 : begin
          //采样状态3
          if((iRxD == StartBit)) begin
            //如果仍然采样到起始位，跳转到S4
            RxST <= RxStates_S4;
          end
          else begin
            RxST <= RxStates_IDLE;
            //如果采样到的不是起始位，跳转回IDLE
          end
        end
        RxStates_S4 : begin
          RxST <= RxStates_S5;
        end
        RxStates_S5 : begin
          RxST <= RxStates_S6;
        end
        RxStates_S6 : begin
          RxST <= RxStates_S7;
        end
        RxStates_S7 : begin
          RxST <= RxStates_Start;
        end
        RxStates_Start : begin
          case(SapST)
                    //bit采样状态机
          SampleSt_IDLE : begin
            //idle状态，所有采样结果清零，
            SapST <= SampleSt_S1;
            //状态跳转到下一采样状态
            SampleSum = {1{1'b0}};
            SampleEnd <= 1'b0;
          end
          SampleSt_S1 : begin
            SapST <= SampleSt_S2;
            //状态跳转到下一采样状态
          end
          SampleSt_S2 : begin
            SapST <= SampleSt_S3;
            //状态跳转到下一采样状态
          end
          SampleSt_S3 : begin
            SapST <= SampleSt_S4;
            //状态跳转到下一采样状态
            SampleSum = SampleSum + iRxD;
            //中点采样3个点
          end
          SampleSt_S4 : begin
            SapST <= SampleSt_S5;
            //状态跳转到下一采样状态
            SampleSum = SampleSum + iRxD;
            //中点采样3个点
          end
          SampleSt_S5 : begin
            SapST <= SampleSt_S6;
            //状态跳转到下一采样状态
            SampleSum = SampleSum + iRxD;
            //中点采样3个点
          end
          SampleSt_S6 : begin
            SapST <= SampleSt_S7;
            //状态跳转到下一采样状态
            sRXD <= SampleSum[1];
            //去3点之和的第二位作为采样到的有效数据											
          end
          SampleSt_S7 : begin
            SapST <= SampleSt_IDLE;
            //状态跳转到IDLE
            SampleEnd <= 1'b1;
            //单bit采样结束
          end
          default : begin
            SapST <= SampleSt_IDLE;
          end
          endcase
          if(SampleEnd == 1'b1) begin
            //如果采样完成，
            if(cnt == (BYTE_WIDTH - 1 + 2)) begin
              //如果整个字采样完成，状态跳转到P1
              RxST <= RxStates_P1;
            end
            else begin
              //如果整个字未采样完成，继续采样
              cnt = cnt + 1;
            end
            if(cnt == 9) begin
              //如果采样的地9个bit不是停止位，则接收帧错误有效
              if(sRXD == ( ~StopBit)) begin
                FErr <= 1'b1;
              end
            end
            if(cnt == 10) begin
              if(sRXD == ( ~StartBit)) begin
                //如果采样的第10个bit不是起始位，则接收帧错误有效
                FErr <= 1'b1;
              end
            end
            if(cnt == 9 || cnt == 10) begin
              //将采样到的有效数据放入移位寄存器总
                          end
            else begin
              RXSHF = {sRXD,RXSHF[BYTE_WIDTH - 1:1]};
            end
          end
        end
        RxStates_P1 : begin
          RxST <= RxStates_P2;
          //P1状态，直接跳转到P2
          //			if iRxD = not StopBit then
          //			   FErr<='1' ;
          //			end if;
        end
        RxStates_P2 : begin
          RxST <= RxStates_P3;
          //P2状态，直接跳转到P3
          if(iRxD == ( ~StopBit)) begin
            //如果接收到的不是停止位，则接收帧错误标志有效
            FErr <= 1'b1;
          end
        end
        RxStates_P3 : begin
          RxST <= RxStates_P4;
          //P3状态，直接跳转到P4
          if(iRxD == ( ~StopBit)) begin
            //如果接收到的不是位，则接收帧错误标志有效
            FErr <= 1'b1;
          end
          RHR <= RXSHF;
          //接收数据放入输出接口
        end
        RxStates_P4 : begin
          RxST <= RxStates_IDLE;
          //P4状态，直接跳转到idle
          if(iRxD == ( ~StopBit)) begin
            //如果接收到的不是位，则接收帧错误标志有效
            FErr <= 1'b1;
          end
          DRdy <= 1'b1;
          //单字节接收完成标志有效
        end
        default : begin
          RxST <= RxStates_IDLE;
        end
        endcase
      end
    end
  end


endmodule
