module epp_h_cfg_tx_front(
    input clk,
    input nReset,
    input [7:0] p_addr,
   // input [31:0] rx_data,

    input wire[2:0] data_type,
    input tx_rd_en,
    output reg [31:0] tx_data,
    //in
    input wire [15:0] pack_age_10,
    //pack_age_10=16'd0,
    input wire [15:0] MinPulse_IGBT_20,//
    input wire [15:0] DeadTime_IGBT_21,
    input wire [15:0] CarrierPeriod_IGBT_30,
    input wire [15:0] FltDisb_H_31,
    input wire [15:0] OVLmt_40,
    input wire [15:0] LVLmt_41,
    input wire [15:0] TempLmt_IGBT_50,
    input wire [15:0] Ver_51,
    input wire [15:0] OverLim_V_61,
    input wire [15:0] UnderLim_V_60,
    //pack_age_10=16'd1,
    input wire [15:0] Ki_Vc_21,
    input wire [15:0] Kp_Vc_20,
    input wire [15:0] LVLmt_Vc_31,
    input wire [15:0] OVLmt_Vc_30,
    input wire [15:0] LVLmt_Int_41,
    input wire [15:0] OVLmt_Int_40,
    input wire [15:0] Kp_Curr_51,
    input wire [15:0] Ki_Curr_50,
    input wire [15:0] LVLmt_Curr_61,
    input wire [15:0] LVLmt_Curr_60,
    input wire [15:0] LVLmt_Int_71,
    input wire [15:0] OV_Int_70,
    input wire [15:0] IntLmt_Curr_81,
    input wire [15:0] IntLmt_Vc_80,
    //pack_age_10=16'd2,
    input wire [15:0] GT_Ki_Vc_21,
    input wire [15:0] GT_Kp_Vc_20,
    input wire [15:0] GT_LVLmt_Vc_31,
    input wire [15:0] GT_OVLmt_Vc_30,
    input wire [15:0] GT_LVLmt_Int_41,
    input wire [15:0] GT_OVLmt_Int_40,
    input wire [15:0] GT_Kp_Curr_51,
    input wire [15:0] GT_Ki_Curr_50,
    input wire [15:0] GT_LVLmt_Curr_61,
    input wire [15:0] GT_LVLmt_Curr_60,
    input wire [15:0] GT_LVLmt_Int_71,
    input wire [15:0] GT_OV_Int_70,
    input wire [15:0] GT_IntLmt_Curr_81,
    input wire [15:0] GT_IntLmt_Vc_80

);
localparam CFG1 = 0;
localparam CFG2 = 1;
localparam CFG3 = 2;
wire is_cfg0 = data_type == CFG1?1:0;
wire is_cfg1 = data_type == CFG2?1:0;
wire is_cfg2 = data_type == CFG3?1:0;
//wire		[15:0]	pack_age_10=16'd0,MinPulse_DAB_11=16'd0,MinPulse_IGBT_11=16'd0;
//wire		[15:0]	pass_cmd_11=16'd0,IGBT_NTC_max_20=16'd0,SiC_NTC_max_21=16'd0;

// wire		[15:0]	ModuleFlt_60=16'd0,ModuleST_61=16'd0,Kp_70=16'd0,Ki_71=16'd0;
// wire		[15:0]	DeadTime_MOS_20=16'd0,CarrierPeriod_MOS_21=16'd0,DeadTime_IGBT_20=16'd0;
// wire		[15:0]	CarrierPeriod_IGBT_21=16'd0;
// wire    [15:0]  ModuleFlt_L_31=16'd0,VdcRef_41=16'd0;
// wire		[15:0]	FltDisb_H_30=16'd0,FltDisb_L_30=16'd0,Vbus_notc30=16'd0;
// wire		[15:0]	OC1Lmt_40=16'd0,Shift_pwm_flg_41=16'd0,OVLmt_40=16'd0,LVLmt_41=16'd0;
// wire		[15:0]	DutyRatio_40=16'd0;
// wire		[15:0]	TempLmt_DAB_50=16'd0,Ver_L_51=16'd0,TempLmt_IGBT_50=16'd0,Ver_51=16'd0;
// wire		[15:0]	Vdc_L_50=16'd0,Vbus_ins_50=16'd0,Vbus_avg_51=16'd0;
// wire		[15:0]	workmode_60=16'd0,OutLim_DAB_61=16'd0;
// wire    [15:0]  ShiftAngle_step_60=16'd0,DAB_OC_Cnt_61=16'd0;
wire [15:0] F_C01_bak_11 = 16'h0; 
wire [15:0] F_C01_bak_31 = 16'h0; 
wire [15:0] F_C01_bak_71 = 16'h0;
wire [15:0] F_C01_bak_70 = 16'h0;
wire [15:0] F_C01_bak_60 = 16'h0; 
wire [15:0] F_C01_bak_80 = 16'h0;
wire [15:0] F_C01_bak_81 = 16'h0;
// wire [15:0] VCmd_IGBT_81;
// wire [15:0] DutyRatio_L_80;
wire tx_rd_en_cfg_0 = is_cfg0 & tx_rd_en;
wire tx_rd_en_cfg_1 = is_cfg1 & tx_rd_en;
wire tx_rd_en_cfg_2  = is_cfg2 & tx_rd_en;
wire[31:0] tx_data_0;
wire[31:0] tx_data_1;
wire[31:0] tx_data_2;
always @(posedge clk or negedge nReset) begin
  if(!nReset) 
    tx_data <= 0;
  else begin 
    case(data_type)
    CFG1:
      tx_data <= tx_data_0;
    CFG2:
      tx_data <= tx_data_1;
    CFG3:
      tx_data <= tx_data_2;
    default:
      tx_data <= 0;
  endcase
end
end
//HBCFG high board
epp_reg_cfg  epp_reg_h_cfg_0 (
    .clk(clk),
    .nReset(nReset),
    .p_addr(p_addr),
    .tx_rd_en(tx_rd_en_cfg_0),
    .tx_data(tx_data_0),
    .reg0({F_C01_bak_11,pack_age_10}),
    .reg1({DeadTime_IGBT_21,MinPulse_IGBT_20}),
    .reg2({FltDisb_H_31,CarrierPeriod_IGBT_30}),
    .reg3({LVLmt_41,OVLmt_40}), //VC
    .reg4({Ver_51,TempLmt_IGBT_50}),
    .reg5({OverLim_V_61,UnderLim_V_60}),  //PI
    .reg6({F_C01_bak_71,F_C01_bak_70}),
    .reg7({F_C01_bak_81,F_C01_bak_80}),
    .reg8(32'h0)
  );
  //low board
// epp_reg_cfg  epp_reg_cfg_2 (
//     .clk(clk),
//     .nReset(nReset),
//     .p_addr(p_addr),
//     .tx_rd_en(tx_rd_en_cfg_1),
//     .tx_data(tx_data_1),
//     .reg0({MinPulse_DAB_11,pack_age_10}),
//     .reg1({CarrierPeriod_DAB_21,DeadTime_MOS_20}),
//     .reg2({F_C01_bak_31,FltDisb_L_30}),
//     .reg3({Shift_pwm_flg_41,OC1Lmt_40}),
//     .reg4({Ver_51,TempLmt_DAB_50}),
//     .reg5({DAB_OC_Cnt_61,ShiftAngle_step_60}),
//     .reg6({F_C01_bak_71,F_C01_bak_70}),
//     .reg7({VCmd_IGBT_81,DutyRatio_L_80}),
//     .reg8(32'h0)
//   );
//high board data1
    epp_reg_cfg  epp_reg_h_cfg_1(
    .clk(clk),
    .nReset(nReset),
    .p_addr(p_addr),
    .tx_rd_en(tx_rd_en_cfg_1),
    .tx_data(tx_data_1),
    .reg0({F_C01_bak_11,pack_age_10}),
    .reg1({Ki_Vc_21,Kp_Vc_20}),
    .reg2({LVLmt_Vc_31,OVLmt_Vc_30}),
    .reg3({LVLmt_Int_41,OVLmt_Int_40}), //int
    .reg4({Kp_Curr_51,Ki_Curr_50}),
    .reg5({LVLmt_Curr_61,LVLmt_Curr_60}),
    .reg6({LVLmt_Int_71,OV_Int_70}),
    .reg7({IntLmt_Curr_81,IntLmt_Vc_80}), //initial
    .reg8(32'h0)
  );
  //并网GT（grid tied）
    epp_reg_cfg  epp_reg_h_cfg_2(
    .clk(clk),
    .nReset(nReset),
    .p_addr(p_addr),
    .tx_rd_en(tx_rd_en_cfg_2),
    .tx_data(tx_data_2),
    .reg0({F_C01_bak_11,pack_age_10}),
    .reg1({GT_Ki_Vc_21,GT_Kp_Vc_20}),
    .reg2({GT_LVLmt_Vc_31,GT_OVLmt_Vc_30}),
    .reg3({GT_LVLmt_Int_41,GT_OVLmt_Int_40}), //int
    .reg4({GT_Kp_Curr_51,GT_Ki_Curr_50}),
    .reg5({GT_LVLmt_Curr_61,GT_LVLmt_Curr_60}),
    .reg6({GT_LVLmt_Int_71,GT_OV_Int_70}),
    .reg7({GT_IntLmt_Curr_81,GT_IntLmt_Vc_80}), //initial
    .reg8(32'h0)
  );

endmodule