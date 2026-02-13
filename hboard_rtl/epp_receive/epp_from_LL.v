module epp_from_LL (
    							input             wire 		clk,              	//clk
								  input					    wire    rst_n,							//power on rst_n		
								  output	          wire	  cfg_rd_en,            	//
					        input	            wire [31:0]	     rx_buff,
								  input							wire     RXrdy                 	//	
);
wire [7:0] p_addr;
    epp_rx_driver  epp_rx_driver_inst (
    .clk(clk),
    .rst_n(rst_n),
    .RXrdy(RXrdy),
    .cfg_addr(p_addr),
    .cfg_rd_en(cfg_rd_en)
  );
  wire [2:0] data_type;

//rx_rd_en delay 2 clk
reg[1:0] rx_rd_en;
wire nReset = rst_n;
always @(posedge clk or negedge nReset) begin
    if(!nReset)begin
      rx_rd_en <= 2'h0;
    end
    else begin
      rx_rd_en[0] <= cfg_rd_en;
      rx_rd_en[1] <= rx_rd_en[0];
    end
end

     wire [15:0] pack_age_10;
     wire [15:0] MinPulse_IGBT_11;
     wire [15:0] MinPulse_DAB_11;
     wire [15:0] ShiftAngle_IGBT_11;
    
     wire [15:0] DeadTime_DAB_20;
     wire [15:0] DeadTime_IGBT_20;
     wire [15:0] pass_cmd_20;

     wire [15:0] CarrierPeriod_IGBT_21;
     wire [15:0] CarrierPeriod_DAB_21;
     wire [15:0] Vcmd_IGBT_21;

     wire [15:0] FltDisb_H_30;
     wire [15:0] FltDisb_L_30;
     wire [15:0] Vbus_notc_30;
     wire [15:0] OC1Lmt_40;
     wire [15:0] Shift_pwm_flg_41;
     wire [15:0] OVLmt_40;
     wire [15:0] LVLmt_41;
     wire [15:0] TempLmt_DAB_50;
     wire [15:0] Ver_L_51;
     wire [15:0] Vbus_avg_51;
     wire [15:0] TempLmt_IGBT_50;
     wire [15:0] Ver_51;
     wire [15:0] Vdc_L_50;
     wire [15:0] Vbus_ins_50;
    // wire [15:0] Vbus_avg_51;
     wire [15:0] workmode_60;
     wire [15:0] OutLim_DAB_61;
     wire [15:0] ShiftAngle_step_60;
     wire [15:0] DAB_OC_Cnt_61;
    
     wire [15:0] DutyRatiL_80;
     wire [15:0] VCmd_IGBT_81;
epp_rx_front  epp_rx_front_inst (
    .clk(clk),
    .nReset(nReset),
    .p_addr(p_addr),
    .data_type(data_type),
    .rx_rd_en(rx_rd_en[1]),
    .rx_data(rx_buff),
    .pack_age_10(pack_age_10),
    .MinPulse_IGBT_11(MinPulse_IGBT_11),
    .MinPulse_DAB_11(MinPulse_DAB_11),
    .ShiftAngle_IGBT_11(ShiftAngle_IGBT_11),
    .DeadTime_DAB_20(DeadTime_DAB_20),
    .DeadTime_IGBT_20(DeadTime_IGBT_20),
    .pass_cmd_20(pass_cmd_20),
    .CarrierPeriod_IGBT_21(CarrierPeriod_IGBT_21),
    .CarrierPeriod_DAB_21(CarrierPeriod_DAB_21),
    .Vcmd_IGBT_21(Vcmd_IGBT_21),
    .FltDisb_H_30(FltDisb_H_30),
    .FltDisb_L_30(FltDisb_L_30),
    .Vbus_notc_30(Vbus_notc_30),
    .OC1Lmt_40(OC1Lmt_40),
    .Shift_pwm_flg_41(Shift_pwm_flg_41),
    .OVLmt_40(OVLmt_40),
    .LVLmt_41(LVLmt_41),
    .TempLmt_DAB_50(TempLmt_DAB_50),
    .Ver_L_51(Ver_L_51),
    .Vbus_avg_51(Vbus_avg_51),
    .TempLmt_IGBT_50(TempLmt_IGBT_50),
    .Ver_51(Ver_51),
    .Vdc_L_50(Vdc_L_50),
    .Vbus_ins_50(Vbus_ins_50),
    .workmode_60(workmode_60),
    .OutLim_DAB_61(OutLim_DAB_61),
    .ShiftAngle_step_60(ShiftAngle_step_60),
    .DAB_OC_Cnt_61(DAB_OC_Cnt_61),
    .DutyRatiL_80(DutyRatiL_80),
    .VCmd_IGBT_81(VCmd_IGBT_81)
  );
endmodule