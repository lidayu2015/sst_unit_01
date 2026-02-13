module epp_rx_front (
    input wire clk,
    input wire nReset,
    input wire [7:0] p_addr,
   // input [31:0] rx_data,

    output wire[2:0] data_type,
    input wire rx_rd_en,
    input wire [31:0] rx_data,
    //in
    output wire [15:0] pack_age_10,

    output wire [15:0] MinPulse_IGBT_11,
    output wire [15:0] MinPulse_DAB_11,
    output wire [15:0] ShiftAngle_IGBT_11,

    output wire [15:0] DeadTime_DAB_20,
    output wire [15:0] DeadTime_IGBT_20,
    output wire [15:0] pass_cmd_20,

    output wire [15:0] CarrierPeriod_IGBT_21,
    output wire [15:0] CarrierPeriod_DAB_21,
    output wire [15:0] Vcmd_IGBT_21,

    output wire [15:0] FltDisb_H_30,
    output wire [15:0] FltDisb_L_30,
    output wire [15:0] Vbus_notc_30,
    output wire [15:0] OC1Lmt_40,
    output wire [15:0] Shift_pwm_flg_41,
    output wire [15:0] OVLmt_40,
    output wire [15:0] LVLmt_41,
    output wire [15:0] TempLmt_DAB_50,
    output wire [15:0] Ver_L_51,
    output wire [15:0] Vbus_avg_51,
    output wire [15:0] TempLmt_IGBT_50,
    output wire [15:0] Ver_51,
    output wire [15:0] Vdc_L_50,
    output wire [15:0] Vbus_ins_50,
    //output wire [15:0] Vbus_avg_51,
    output wire [15:0] workmode_60,
    output wire [15:0] OutLim_DAB_61,
    output wire [15:0] ShiftAngle_step_60,
    output wire [15:0] DAB_OC_Cnt_61,
    
    output wire [15:0] DutyRatiL_80,
    output wire [15:0] VCmd_IGBT_81
);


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
//wire rx_rd_en;
epp_rx_reg  epp_rx_reg_inst (
    .clk(clk),
    .nReset(nReset),
    .p_addr(p_addr),
    .rx_rd_en(rx_rd_en),
    .rx_data(rx_data),
    .run_state(run_state),
    .data_type(data_type),
    .reg0(reg0),
    .reg1(reg1),
    .reg2(reg2),
    .reg3(reg3),
    .reg4(reg4),
    .reg5(reg5),
    .reg6(reg6),
    .reg7(reg7),
    .reg8(reg8)
  );
  //reg 0
  epp_rx_slip_reg  epp_rx_slip_reg_u0 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h1)),
    .data_in(reg0),
    .data_out0( ),
    .data_out1(MinPulse_IGBT_11)
  );
    epp_rx_slip_reg  epp_rx_slip_reg_r0 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h2)),
    .data_in(reg0),
    .data_out0( ),
    .data_out1(MinPulse_DAB_11)
  );
  epp_rx_slip_reg  epp_rx_slip_reg_p0 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h3)),
    .data_in(reg0),
    .data_out0( ),
    .data_out1(ShiftAngle_IGBT_11)
  );
  //reg 1
  epp_rx_slip_reg  epp_rx_slip_reg_u1 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h1)),
    .data_in(reg1),
    .data_out0(DeadTime_IGBT_20),
    .data_out1(CarrierPeriod_IGBT_21)
  );
    epp_rx_slip_reg  epp_rx_slip_reg_r1 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h2)),
    .data_in(reg1),
    .data_out0( DeadTime_DAB_20),
    .data_out1(CarrierPeriod_DAB_21)
  );
  epp_rx_slip_reg  epp_rx_slip_reg_p1 (
    .clk(clk),
    .nReset(nReset),
    .data_en(save_reg_flag &&(data_type == 2'h3)),
    .data_in(reg1),
    .data_out0( pass_cmd_20),
    .data_out1(Vcmd_IGBT_21)
  );
 
  //
endmodule