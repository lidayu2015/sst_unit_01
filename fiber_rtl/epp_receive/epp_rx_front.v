module epp_rx_front (
    input wire clk,
    input wire nReset,
    input wire [7:0] p_addr,
   // input [31:0] rx_data,

    output wire[2:0] data_type,
    input wire rx_rd_en,
    input wire [31:0] rx_data,
    //in
    output wire [15:0] pack_age_10

 
);


  wire [15:0] MinPulse_IGBT_20;
  wire [15:0] DeadTime_IGBT_21;
  wire [15:0] CarrierPeriod_IGBT_30;
  wire [15:0] FltDisb_H_31;
  wire [15:0] OVLmt_40;
  wire [15:0] LVLmt_41;
  wire [15:0] TempLmt_IGBT_50;
  wire [15:0] Ver_51;
  wire [15:0] OverLim_V_61;
  wire [15:0] UnderLim_V_60;
  wire [15:0] Ki_Vc_21;
  wire [15:0] Kp_Vc_20;
  wire [15:0] LVLmt_Vc_31;
  wire [15:0] OVLmt_Vc_30;
  wire [15:0] LVLmt_Int_41;
  wire [15:0] OVLmt_Int_40;
  wire [15:0] Kp_Curr_51;
  wire [15:0] Ki_Curr_50;
  wire [15:0] LVLmt_Curr_61;
  wire [15:0] LVLmt_Curr_60;
  wire [15:0] LVLmt_Int_71;
  wire [15:0] OV_Int_70;
  wire [15:0] IntLmt_Curr_81;
  wire [15:0] IntLmt_Vc_80;
  wire [15:0] GT_Ki_Vc_21;
  wire [15:0] GT_Kp_Vc_20;
  wire [15:0] GT_LVLmt_Vc_31;
  wire [15:0] GT_OVLmt_Vc_30;
  wire [15:0] GT_LVLmt_Int_41;
  wire [15:0] GT_OVLmt_Int_40;
  wire [15:0] GT_Kp_Curr_51;
  wire [15:0] GT_Ki_Curr_50;
  wire [15:0] GT_LVLmt_Curr_61;
  wire [15:0] GT_LVLmt_Curr_60;
  wire [15:0] GT_LVLmt_Int_71;
  wire [15:0] GT_OV_Int_70;
  wire [15:0] GT_IntLmt_Curr_81;
  wire [15:0] GT_IntLmt_Vc_80;

wire [31:0] reg0 ;
wire [31:0] reg1 ;
wire [31:0] reg2 ;
wire [31:0] reg3 ;
wire [31:0] reg4 ;
wire [31:0] reg5 ;
wire [31:0] reg6 ;
wire [31:0] reg7 ;
wire [31:0] reg8;
wire [15:0] run_state;

reg rx_rd_en_r = 0;
always @(posedge clk or negedge nReset)begin
  if(!nReset) begin
    rx_rd_en_r <= 0;
  end
  else begin
    rx_rd_en_r <= rx_rd_en;
  end
end
assign pack_age_10 = reg0[15:0];
wire save_reg_flag = (rx_rd_en_r) & (!rx_rd_en);
assign data_type = pack_age_10[1:0];
epp_rx_reg  epp_rx_reg_inst (
    .clk(clk),
    .nReset(nReset),
    .p_addr(p_addr),
    .rx_rd_en(rx_rd_en),
    .rx_data(rx_data),
    .run_state(run_state),
    .data_type(data_type),
    .reg1(reg1),
    .reg2(reg2),
    .reg3(reg3),
    .reg4(reg4),
    .reg5(reg5),
    .reg6(reg6),
    .reg7(reg7),
    .reg8(reg8)
  );
//data_type = 1
  //reg 2
  epp_rx_slip_reg  epp_rx_slip_reg_u2 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h1)),
    .data_in(reg2),
    .data_out0(MinPulse_IGBT_20),
    .data_out1(DeadTime_IGBT_21)
  );
    epp_rx_slip_reg  epp_rx_slip_reg_u3 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h1)),
    .data_in(reg3),
    .data_out0(CarrierPeriod_IGBT_30),
    .data_out1(FltDisb_H_31)
  );
    epp_rx_slip_reg  epp_rx_slip_reg_u4 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h1)),
    .data_in(reg4),
    .data_out0(OVLmt_40),
    .data_out1(LVLmt_41)
  );
    epp_rx_slip_reg  epp_rx_slip_reg_u5 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h1)),
    .data_in(reg5),
    .data_out0(TempLmt_IGBT_50),
    .data_out1(Ver_51)
  );
    epp_rx_slip_reg  epp_rx_slip_reg_u6 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h1)),
    .data_in(reg6),
    .data_out0(UnderLim_V_60),
    .data_out1(OverLim_V_61)
  );
  //   epp_rx_slip_reg  epp_rx_slip_reg_u7 (
  //   .clk(clk),
  //   .nReset(nReset),
  //   .data_en(save_reg_flag &&(data_type == 2'h1)),
  //   .data_in(reg7),
  //   .data_out0(MinPulse_IGBT_20),
  //   .data_out1(DeadTime_IGBT_21)
  // );
  //
  epp_rx_slip_reg  epp_rx_slip_reg_r2 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h2)),
    .data_in(reg2),
    .data_out0(Kp_Vc_20),
    .data_out1(Ki_Vc_21)
  );
    epp_rx_slip_reg  epp_rx_slip_reg_r3 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h2)),
    .data_in(reg3),
    .data_out0(OVLmt_Vc_30),
    .data_out1(LVLmt_Vc_31)
  );
    epp_rx_slip_reg  epp_rx_slip_reg_r4 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h2)),
    .data_in(reg4),
    .data_out0(OVLmt_Int_40),
    .data_out1(LVLmt_Int_41)
  );
    epp_rx_slip_reg  epp_rx_slip_reg_r5 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h2)),
    .data_in(reg5),
    .data_out0(Ki_Curr_50),
    .data_out1(Kp_Curr_51)
  );
    epp_rx_slip_reg  epp_rx_slip_reg_r6 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h2)),
    .data_in(reg6),
    .data_out0(LVLmt_Curr_60),
    .data_out1(LVLmt_Curr_61)
  );
      epp_rx_slip_reg  epp_rx_slip_reg_r7 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h2)),
    .data_in(reg6),
    .data_out0(OV_Int_70),
    .data_out1(LVLmt_Int_71)
  );
     epp_rx_slip_reg  epp_rx_slip_reg_r8 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h2)),
    .data_in(reg6),
    .data_out0(IntLmt_Vc_80),
    .data_out1(IntLmt_Curr_81)
    );
 //-----------------------------------
      epp_rx_slip_reg  epp_rx_slip_reg_k2 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h3)),
    .data_in(reg2),
    .data_out0(GT_Kp_Vc_20),
    .data_out1(GT_Ki_Vc_21)
  );
    epp_rx_slip_reg  epp_rx_slip_reg_k3 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h3)),
    .data_in(reg3),
    .data_out0(GT_OVLmt_Vc_30),
    .data_out1(GT_LVLmt_Vc_31)
  );
    epp_rx_slip_reg  epp_rx_slip_reg_k4 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h3)),
    .data_in(reg4),
    .data_out0(GT_OVLmt_Int_40),
    .data_out1(GT_LVLmt_Int_41)
  );
    epp_rx_slip_reg  epp_rx_slip_reg_k5 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h3)),
    .data_in(reg5),
    .data_out0(GT_Ki_Curr_50),
    .data_out1(GT_Kp_Curr_51)
  );
    epp_rx_slip_reg  epp_rx_slip_reg_k6 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h3)),
    .data_in(reg6),
    .data_out0(GT_LVLmt_Curr_60),
    .data_out1(GT_LVLmt_Curr_61)
  );
      epp_rx_slip_reg  epp_rx_slip_reg_k7 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h3)),
    .data_in(reg6),
    .data_out0(GT_OV_Int_70),
    .data_out1(GT_LVLmt_Int_71)
  );
     epp_rx_slip_reg  epp_rx_slip_reg_k8 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h3)),
    .data_in(reg6),
    .data_out0(GT_IntLmt_Vc_80),
    .data_out1(GT_IntLmt_Curr_81)
    );
  //
endmodule