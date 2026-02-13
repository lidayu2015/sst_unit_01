
module epp_to_LL (
    input clk,
    input nReset,
   
    input [3:0]run_state,
    output epp_cmd,
    output [31:0] tx_data,
    output reg epp_tx_en,
    
    input wire cfg0_rx_ok,
    input wire cfg1_rx_ok,
    input wire cfg2_rx_ok,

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
wire int_20K_pulse;
wire tx_rd_en ;
reg tx_rd_en_r;
always @(posedge clk or negedge nReset) begin
  if(!nReset) begin
     epp_tx_en <= 0;
     tx_rd_en_r<= 0;
  end
  else begin
    tx_rd_en_r <= tx_rd_en;
    epp_tx_en <=  tx_rd_en_r;
  end

end
wire [7:0] p_addr;
reg [2:0] data_type;
int_gen  int_gen_inst (
    .CLK(clk),
    .nReset(nReset),
    .int_20K_pulse(int_20K_pulse)
  );  
reg [15:0] pack_age_10 = 16'd0;

  epp_h_cfg_tx_front  epp_h_cfg_tx_front_inst (
    .clk(clk),
    .nReset(nReset),
    .p_addr(p_addr),
    .data_type(data_type),
    .tx_rd_en(tx_rd_en),
    .tx_data(tx_data),
    .pack_age_10(pack_age_10),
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


epp_send_driver  epp_send_driver_inst (
    .clk(clk),
    .rst_n(nReset),
    .start_signal(int_20K_pulse),
    .cfg_addr(p_addr),
    .tx_rd_en(tx_rd_en),
    .epp_cmd(epp_cmd)
  );
wire epp_cmd_pose;
posedge_side epp_posedge_side(
   .clk(clk),
    .nReset(nReset),
    .data_in(epp_cmd),
    .data_out(epp_cmd_pose)
);
  typedef enum{
  TYPE0,
  TYPE1,
  TYPE2
  } send_state_t;
  send_state_t c_state;
  send_state_t n_state;
  always @(posedge clk or negedge nReset) begin
    if(!nReset) 
      c_state <= TYPE0;
    else
      c_state <= n_state;
  end
  always @(*) begin
    case(c_state) 
      TYPE0:
        if(epp_cmd_pose)
          n_state <= TYPE1;
      TYPE1:
         if(epp_cmd_pose)
          n_state  <= TYPE2;
      TYPE2:
          if(epp_cmd_pose)
            n_state  <= TYPE0;
      default:
          n_state  <= TYPE0;
    endcase
    
  end
  always @(posedge clk or negedge nReset) begin
    if(!nReset) begin
      data_type <= 0;
      pack_age_10 <= 16'd1;
    end
    else
      case(c_state) 
      TYPE0:begin
              data_type <= 3'h0;
              pack_age_10 <= 16'd1;
            end
      TYPE1: begin
          data_type  <= 3'h1;
          pack_age_10 <= 16'd2;
      end
      TYPE2: begin
          data_type  <= 3'h2;
          pack_age_10 <= 16'd3;
      end
      default: begin
          data_type  <= 3'h0;
          pack_age_10 <= 16'd1;
      end
      endcase
  end
endmodule