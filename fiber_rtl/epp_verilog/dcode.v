// File dcode.vhd translated with vhd2vl 3.0 VHDL to Verilog RTL translator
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
///* Description: Manthester code file    					 */
///* Author:     				                            */
///* Date:    -6-19                                     */
///*======================================================*/
// no timescale needed

module dcode(
input wire clk,
input wire Clk_8Div,
input wire Clk_4Div,
input wire nReset,
input wire datain,
output wire dataout
);

//8分频时钟
//4分频时钟
//模块复位信号
//NRZ串行数据输入


//曼码串行数据输出

reg [1:0] con;
reg flag;

  
  always @(posedge clk or negedge nReset) begin
    if(nReset == 1'b0) begin
      con <= 2'b00;
    end else begin
      if(Clk_4Div == 1'b1) begin
        con[1] <= con[0];
        con[0] <= Clk_8Div;
      end
    end
  end

  ///**********************************************************************
  //功能描述:  曼码编码模块
  //输　  入:  8分频时钟移位寄存信号，NRZ串行输入数据
  //输　  出:  曼码输出数据
  //作　  者:    
  //最后修改:    年6月19日          
  //***********************************************************************/	  
  always @(posedge clk or negedge nReset) begin
    if(nReset == 1'b0) begin
      flag <= 1'b0;
    end else begin
      if(Clk_4Div == 1'b1) begin
        if(con == 2'b00 || con == 2'b11) begin
          //根据时钟采样数据的边沿和中点，	
          flag <= flag;
        end
        else if(con == 2'b10) begin
          flag <=  ~flag;
        end
        else begin
          if(datain == 1'b1) begin
            //判断数据的边沿和中点产生曼码
            flag <= flag;
          end
          else begin
            flag <=  ~flag;
          end
        end
      end
    end
  end

  assign dataout = flag;
    //曼码输出

endmodule
