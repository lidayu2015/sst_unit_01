// File ddecode.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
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
///*           Copyright(c)   ,    Co., Ltd.          */
///*                 ALL RIGHTS RESERVED                  */
///* Product: COMMON CONTROL                              */
///* Filename: EPP.vhd                           			 */
///* Description: Manthester decode file    					 */
///* Author:     				                            */
///* Date:    -6-19                                     */
///*======================================================*/
// no timescale needed

module ddecode(
input wire clk0,
input wire Clk_8Div,
input wire nReset,
input wire datain,
output reg dataout
);

//模块时钟
//8分频时钟
//复位信号
//曼码输入
//NRZ码输出

parameter [1:0]
  IDLE_typ = 0,
  Detect1_typ = 1,
  Samp_typ = 2,
  Buff1_typ = 3;
  //发送FIFO状态
reg [1:0] state;
reg [7:0] co;

  ///**********************************************************************
  //功能描述:  时钟采样模块
  //输　  入:  0分频模块时钟，复位信号，曼码串行数据
  //输　  出:  串行曼码数据8位移位寄存器
  //作　  者:    
  //最后修改:    年6月19日          
  //***********************************************************************/	
  always @(posedge clk0 or negedge nReset) begin
    if(nReset == 1'b0) begin
      co <= 8'b00000000;
    end else begin
      co[7:1] <= co[6:0];
      //对串行曼码数据进行8变频采样
      co[0] <= datain;
      //将采样结果存入8为的滑动窗中
    end
  end

  ///**********************************************************************
  //功能描述:  解码模块
  //输　  入:  0分频模块时钟，复位信号，串行曼码数据8位移位寄存器
  //输　  出:  NRZ码串行数据输出
  //作　  者:    
  //最后修改:    年6月19日          
  //***********************************************************************/	 
  always @(posedge clk0 or negedge nReset) begin : P1
    reg [31:0] cnt;

    if((nReset == 1'b0)) begin
      state <= IDLE_typ;
      dataout <= 1'b0;
      cnt = 0;
    end else begin
      if(co == 8'b00000000 || co == 8'b11111111) begin
        //数据边沿对准判断，实时矫正
        state <= IDLE_typ;
        //优先级最高，如果数据发生偏移
        dataout <= 1'b1;
        //可及时矫正，放置数据错位
        cnt = 0;
      end
      else begin
        case(state)
        IDLE_typ : begin
          //空闲状态
          state <= Detect1_typ;
          dataout <= 1'b1;
          cnt = 0;
        end
        Detect1_typ : begin
          //检测缓存状态
          cnt = cnt + 1;
          if(cnt == 6) begin
            //延时7个时钟，确保采样时数据对齐
            state <= Samp_typ;
          end
        end
        Samp_typ : begin
          //采样数据判断状态
          if(co[6:5] == co[2:1]) begin
            //采样中间两位
            dataout <= 1'b1;
          end
          else begin
            dataout <= 1'b0;
          end
          state <= Buff1_typ;
          cnt = 0;
        end
        Buff1_typ : begin
          //采样缓冲状态
          cnt = cnt + 1;
          if(cnt == 7) begin
            //延时8个时钟，确保采样时数据对齐
            state <= Samp_typ;
          end
        end
        default : begin
        end
        endcase
      end
    end
  end


endmodule
