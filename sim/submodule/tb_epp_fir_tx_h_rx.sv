`timescale 1ns/1ns
module tb_epp_fir_tx_h_rx;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
//Ports
  reg clk;
  reg nReset;

  wire epp_cmd;
  wire [31:0] tx_data;
  wire cfg_rd_en;
  reg[3:0] run_state;
  bit[15:0] reg_cfg[0:40];


  wire [15:0] MinPulse_IGBT_20 = reg_cfg[0];
  wire [15:0] DeadTime_IGBT_21 = reg_cfg[1];
  wire [15:0] CarrierPeriod_IGBT_30 = reg_cfg[2];
  wire [15:0] FltDisb_H_31  = reg_cfg[3];
  wire [15:0] OVLmt_40  = reg_cfg[4];
  wire [15:0] LVLmt_41 = reg_cfg[5];
  wire [15:0] TempLmt_IGBT_50 = reg_cfg[6];
  wire [15:0] Ver_51 = reg_cfg[7];
  wire [15:0] OverLim_V_61 = reg_cfg[8];
  wire [15:0] UnderLim_V_60 = reg_cfg[9];
  //
  wire [15:0] Ki_Vc_21 = reg_cfg[10];
  wire [15:0] Kp_Vc_20 = reg_cfg[11];
  wire [15:0] LVLmt_Vc_31 = reg_cfg[12];
  wire [15:0] OVLmt_Vc_30 = reg_cfg[13];
  wire [15:0] LVLmt_Int_41 = reg_cfg[14];
  wire [15:0] OVLmt_Int_40 = reg_cfg[15];
  wire [15:0] Kp_Curr_51 = reg_cfg[16];
  wire [15:0] Ki_Curr_50 = reg_cfg[17];
  wire [15:0] LVLmt_Curr_61 = reg_cfg[18];
  wire [15:0] LVLmt_Curr_60 = reg_cfg[19];
  wire [15:0] LVLmt_Int_71 = reg_cfg[20];
  wire [15:0] OV_Int_70 = reg_cfg[21];
  wire [15:0] IntLmt_Curr_81 = reg_cfg[22];
  wire [15:0] IntLmt_Vc_80 = reg_cfg[23];
  // GT
  wire [15:0] GT_Ki_Vc_21 = reg_cfg[24];
  wire [15:0] GT_Kp_Vc_20 = reg_cfg[25];
  wire [15:0] GT_LVLmt_Vc_31 = reg_cfg[26];
  wire [15:0] GT_OVLmt_Vc_30 = reg_cfg[27];
  wire [15:0] GT_LVLmt_Int_41 = reg_cfg[28];
  wire [15:0] GT_OVLmt_Int_40 = reg_cfg[29];
  wire [15:0] GT_Kp_Curr_51 = reg_cfg[30];
  wire [15:0] GT_Ki_Curr_50 = reg_cfg[31];
  wire [15:0] GT_LVLmt_Curr_61 = reg_cfg[32];
  wire [15:0] GT_LVLmt_Curr_60 = reg_cfg[33];
  wire [15:0] GT_LVLmt_Int_71 = reg_cfg[34];
  wire [15:0] GT_OV_Int_70 = reg_cfg[35];
  wire [15:0] GT_IntLmt_Curr_81 = reg_cfg[36];
  wire [15:0] GT_IntLmt_Vc_80 = reg_cfg[37];

  wire cfg0_rx_ok = 1;
  wire cfg1_rx_ok = 1;
  wire cfg2_rx_ok = 1;
  
 wire epp_tx_en;
epp_to_LL  epp_to_LL_inst (
  
    .clk(clk),
    .nReset(nReset),
    .run_state(run_state),
    .epp_cmd(epp_cmd),
    .tx_data(tx_data),
    .epp_tx_en(epp_tx_en),

    .cfg0_rx_ok(cfg0_rx_ok),
    .cfg1_rx_ok(cfg1_rx_ok),
    .cfg2_rx_ok(cfg2_rx_ok),

    .MinPulse_IGBT_20(MinPulse_IGBT_20),
    .DeadTime_IGBT_21(DeadTime_IGBT_21),
    .CarrierPeriod_IGBT_30(CarrierPeriod_IGBT_30),
    .FltDisb_H_31(FltDisb_H_31),
    .OVLmt_40(OVLmt_40),
    .LVLmt_41(LVLmt_41),
    .TempLmt_IGBT_50(TempLmt_IGBT_50),
    .Ver_51(Ver_51),
    .OverLim_V_61(OverLim_V_61),
    .UnderLim_V_60(UnderLim_V_60),
    .Ki_Vc_21(Ki_Vc_21),
    .Kp_Vc_20(Kp_Vc_20),
    .LVLmt_Vc_31(LVLmt_Vc_31),
    .OVLmt_Vc_30(OVLmt_Vc_30),
    .LVLmt_Int_41(LVLmt_Int_41),
    .OVLmt_Int_40(OVLmt_Int_40),
    .Kp_Curr_51(Kp_Curr_51),
    .Ki_Curr_50(Ki_Curr_50),
    .LVLmt_Curr_61(LVLmt_Curr_61),
    .LVLmt_Curr_60(LVLmt_Curr_60),
    .LVLmt_Int_71(LVLmt_Int_71),
    .OV_Int_70(OV_Int_70),
    .IntLmt_Curr_81(IntLmt_Curr_81),
    .IntLmt_Vc_80(IntLmt_Vc_80),
    .GT_Ki_Vc_21(GT_Ki_Vc_21),
    .GT_Kp_Vc_20(GT_Kp_Vc_20),
    .GT_LVLmt_Vc_31(GT_LVLmt_Vc_31),
    .GT_OVLmt_Vc_30(GT_OVLmt_Vc_30),
    .GT_LVLmt_Int_41(GT_LVLmt_Int_41),
    .GT_OVLmt_Int_40(GT_OVLmt_Int_40),
    .GT_Kp_Curr_51(GT_Kp_Curr_51),
    .GT_Ki_Curr_50(GT_Ki_Curr_50),
    .GT_LVLmt_Curr_61(GT_LVLmt_Curr_61),
    .GT_LVLmt_Curr_60(GT_LVLmt_Curr_60),
    .GT_LVLmt_Int_71(GT_LVLmt_Int_71),
    .GT_OV_Int_70(GT_OV_Int_70),
    .GT_IntLmt_Curr_81(GT_IntLmt_Curr_81),
    .GT_IntLmt_Vc_80(GT_IntLmt_Vc_80)
  );
  wire[0:0] RD;
  wire[0:0] TX;
  assign RD[0] = TX[0];
  wire clk_100MHz;
  wire rst_n;
  assign clk_100MHz = clk;
  assign rst_n = nReset;
  wire TxFIFOWrite_H = epp_tx_en;
  wire TxCMD_H = epp_cmd;
  wire [31:0] tx_buff_H = tx_data;
  wire [31:0] rx_buff_H;
  wire TxDone_H;
  logic RxFIFORead_H;
  logic RxFIFOEmpty_H;
  logic RxErrorAll_H;
  wire RXrdy_H;
  EPP H_voltage(
				.CLK(clk_100MHz),					//input			系统输入时钟输出       
				.nReset(rst_n),						//input			系统复位输入
				.Data_CLK(clk_100MHz),				//input			采样时钟时钟
				.TxD(TX[0]),						//output		发送串行数据缓冲位
				.RxD(RD[0]),						//input			接收串行数据缓冲位
				.TxFIFOWrite(TxFIFOWrite_H),		//input			发送FIFO写信号，微分			                                                                  
				.TxCMD(TxCMD_H),					//input			发送数据命令
				.EPPTXBUF(tx_buff_H),				//input[31:0]	发送器buffer
				.TxDone(TxDone_H),					//output		发送FIFO数据入口                                                                     
				.RxFIFORead(RxFIFORead_H),			//input			接收FIFO读信号，微分接收FIFO复位命令		
				.EPPRXBUF(rx_buff_H),				//output[31:0]	接收FIFO数据入口
				.RXrdy(RXrdy_H),					//output		接收数据成功
				.RxFIFOEmpty(RxFIFOEmpty_H),		//output		接受fifo空标志位		
				.RxErrorAll(RxErrorAll_H)			//output		接收错误标志发送失败
);

epp_from_LL  epp_from_LL_inst (
    .clk(clk),
    .rst_n(rst_n),
    .cfg_rd_en(RxFIFORead_H),
    .rx_buff(rx_buff_H),
    .RXrdy(RXrdy_H)
  );

always #5  clk = ! clk ;
initial begin
	    #3ms $finish;
end

task gen_init_cfg ;
  foreach (reg_cfg[i]) begin
    foreach(reg_cfg[i]) reg_cfg[i]=0;
  end
endtask
task gen_random_cfg; 
  foreach (reg_cfg[i]) begin
    foreach(reg_cfg[i]) reg_cfg[i]=$urandom_range(0,16'hffff);
  end
endtask
initial begin
   clk = 0;
   nReset = 1;
   run_state = 0;
   //RxFIFORead_H = 0;
   #10 nReset = 0;
   #10 nReset = 1;
end
initial begin
  gen_init_cfg;
  #100;
  gen_random_cfg;
  //3个中断后更新random
  #40us;
  forever begin
    #150us;
    gen_random_cfg;
  end
end
wire data_equal;
data_comp  data_comp_inst (
    .clk(clk),
    .nReset(nReset),
    .data_en(epp_from_LL_inst.epp_rx_front_inst.save_reg_flag),
    .data1(MinPulse_IGBT_20),
    .data2(epp_from_LL_inst.epp_rx_front_inst.MinPulse_IGBT_20),
    .data_equal(data_equal)
  );
/*
assert property (
  @(posedge clk) disable iff(!rst_n)
    if(epp_from_LL_inst.epp_rx_front_inst.save_reg_flag)
      MinPulse_IGBT_11 == epp_from_LL_inst.epp_rx_front_inst.MinPulse_IGBT_11
) 
else  begin 
  $display("error");
end
  */
// initial begin
//     forever begin
//         epp_read;
//     end
// end
// task epp_read; // RX rdy拉高后，读取数据直到FIFO读空//最后一个是空的
// 	wait (RXrdy_H);
// 	@(posedge clk_100MHz);
// 	RxFIFORead_H <=1;
// 	begin:read_while
// 		while(1)
// 		begin
// 			@(posedge clk_100MHz)
// 			if( RxFIFOEmpty_H == 1)
// 				begin
// 					RxFIFORead_H <= 1'b0;
// 					disable read_while; 	
// 				end
// 		end
// 	end
// endtask
endmodule