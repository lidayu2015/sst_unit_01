//////////////////////////////////////////////////////////////////////////////////
// Company:        
// Engineer:       
// Create Date:    
// Module Name:    Send_receive_data
// Project Name:   modelctrl
// Target Devices: EP4CE10E22I7N
// Tool versions:  quartus 13.0sp1
// Description:    read or write data to both high voltage side and fiber board,
//						 cover the situation of starting from high voltage side or low voltage side.
//	version:			 V1.0		  
//////////////////////////////////////////////////////////////////////////////////
module Send_receive_data_L (
								input             		clk_100MHz,              	//clk
								input							rst_n,							//power on rst_n
								input							rst_s,							//soft rst
					         	output	reg				TxFIFOWrite_H,             //
					         	output	reg				TxFIFOWrite_F,
								output	reg				TxCMD_H,                   //
					            output	reg				TxCMD_F,       
								output	reg	[31:0] 	tx_buff_H,              	//
					            output	reg	[31:0] 	tx_buff_F,
								output	wire	      	RxFIFORead_H,            	//
					            output	wire	      	RxFIFORead_F, 
								input				  			TxDone_H,                	//
					            input				  			TxDone_F,  
								input				[31:0] 	rx_buff_H,              	//
					            input			   [31:0]	rx_buff_F,
								input							RXrdy_H,                 	//		
								input							RXrdy_F,
 /*****************************dsp下发模块板配置区********************************/							
								output	reg	[15:0]	DeadTime_DAB_out,						         								
								output	reg	[15:0]	CarrierPeriod_DAB_out,				
								output	reg	[15:0]	MinPulse_DAB_out,				
								output	reg	[15:0]	OCLmt_out,
/*****************************dsp下发模块板广播数据	*****************************/
								output  	reg	[15:0]	DutyRatio,
								output  	reg   [15:0]	pass_cmd,
								//output	wire	[15:0]	ModuleST_H_bak,
								//output	reg	[15:0]	ModuleFlt_H_bak,
								output  	reg   [15:0]	pack_age,
							   	output	reg				charge_fail,	
								output	reg				charge_disable,				// go to PWM module, to disable pulse charge					
/*****************************电流以及温度输出************************************/
								input    		[15:0] 	Triangle_wave,
								input    		[15:0] 	SiC_NTC_max_L,					 
								output	reg	[15:0] 	FltDisb_L,						// flt disable 
								output	reg	[15:0]	FltDisb_H,
								//input				[15:0]	IlkMax,
								//input				[15:0]	IlkMin,
								input				[11:0]	IlkAbs,
/*****************************母线电压以及温度输出********************************/									
								output	wire				Down_Comm_H,						 
								output	wire				Down_Comm_F,
								output	reg	[15:0]	TempLmt_DAB_out,		
								output	reg	[15:0]	ShiftAngle_step_out,
								output	reg	[15:0]	DAB_OC_Cnt_out,		
								output  	reg   [15:0]	Kp,			
								output	reg	[15:0]	Ki,	
								//output	reg	[15:0]	IntDefault,
								//output	reg	[15:0]	IntLimUp,
								//output	reg	[15:0]	IntLimDn,
								output  	reg   [15:0]	VdcRef,	
								output  	reg   [15:0]	OutLim_DAB_out,
								output  	reg   [15:0]	OutLim_DAB_out_N,
								output  	reg   [15:0]	Vbus_notch,					// go to phase shifit angle calculation module			
								output  	reg   [15:0]	Vbus_avg,				   // go to phase shifit angle calculation module
								//input		wire	[15:0]	Rec_reg_out,
								//input		wire	[15:0]	PWM_Rec_reg,
								//input		wire	[15:0]	Cmd_Rec_reg_out,
								//input		wire				PWM_RESET_F,		   // PWM kill signal
								//input		wire				PWM_RESET_F_buf1,
								//input		wire				PWM_RESET_F_buf2,
								input		wire	[15:0]	DlyAgl_out,				   // DAB shift phase angle
								input		wire	[15:0]	DutyRatio_L,            // 低压侧实际占空比
/*****************************模块故障字状态字************************************/
								input     		[15:0] 	ModuleFlt_L,
								input     		[15:0] 	ModuleST_L,
								input     		[15:0] 	ModuleFlt_H,
								output     		[15:0] 	ModuleFlt_H_bak,
								output 	reg				H_startmode,				// go to PWM module, to control pulse charge
								output	reg				L_startmode,
								output	reg				startconfig_err,
								output	reg	[15:0]	Vdc_L
							   );		

 
localparam			ver=16'h0407;	
localparam			check_H_1=16'haabb;
localparam			check_H_2=16'h55aa;	
localparam			check_F_1=16'hAA55;
localparam			check_F_2=16'h9966;
//variable defination
/////////////////////////variable from high voltage side////////////////////////
reg		[15:0]	H_pack_age_10=16'd0,H_MinPulse_DAB_11=16'd0,H_MinPulse_IGBT_11=16'd0;
reg		[15:0]	H_pass_cmd_11=16'd0,H_IGBT_NTC_max_20=16'd0,H_SiC_H_NTC_max_21=16'd0,H_ModuleFlt_L_31=16'd0,H_VdcRef_41=16'd0;
reg		[15:0]	H_ModuleFlt_H_60=16'd0,H_ModuleST_H_61=16'd0,H_Kp_70=16'd0,H_Ki_71=16'd0;
reg		[15:0]	H_DeadTime_MOS_20=16'd0,H_CarrierPeriod_MOS_21=16'd0,H_DeadTime_IGBT_20=16'd0;
reg		[15:0]	H_CarrierPeriod_IGBT_21=16'd0;
reg		[15:0]	H_FltDisb_H_30=16'd0,H_FltDisb_L_30=16'd0,H_Vbus_notch_30=16'd0;
reg		[15:0]	H_OC1Lmt_40=16'd0,H_Shift_pwm_flg_41=16'd0,H_OVLmt_40=16'd0,H_LVLmt_41=16'd0;
reg		[15:0]	H_DutyRatio_40=16'd0;
reg		[15:0]	H_TempLmt_DAB_50=16'd0,H_Ver_L_51=16'd0,H_TempLmt_IGBT_50=16'd0,H_Ver_H_51=16'd0;
reg		[15:0]	H_Vdc_L_50=16'd0,H_Vbus_ins_50=16'd0,H_Vbus_avg_51=16'd0;
reg		[15:0]	H_workmode_60=16'd0,H_OutLim_DAB_61=16'd0;
reg      [15:0]   H_ShiftAngle_step_60=16'd0,H_DAB_OC_Cnt_61=16'd0;
////////////////////////////variable from fibre board//////////////////////
reg		[15:0]	F_pack_age_10=16'd0,F_MinPulse_DAB_11=16'd0,F_MinPulse_IGBT_11=16'd0,F_ShiftAngle_IGBT_11=16'd0;
reg		[15:0]	F_DeadTime_DAB_20=16'd0,F_CarrierPeriod_DAB_21=16'd0,F_DeadTime_IGBT_20=16'd0;
reg		[15:0]	F_CarrierPeriod_IGBT_21=16'd0,F_pass_cmd_20=16'd0,F_VCmd_IGBT_21=16'd0;
reg		[15:0]	F_FltDisb_H_30=16'd0,F_FltDisb_L_30=16'd0,F_syn_flag_31=16'd0;
reg		[15:0]	F_OC1Lmt_40=16'd0,F_Shift_pwm_flg_41=16'd0,F_OVLmt_40=16'd0,F_LVLmt_41=16'd0;
reg		[15:0]	F_DutyRatio_40=16'd0,F_VdcChrgLmt_41=16'd0,F_Vdc_H_51=16'd0,F_Vdc_L_50=16'd0;
reg		[15:0]	F_TempLmt_IGBT_50=16'd0,F_Ver_L_51=16'd0,F_TempLmt_DAB_50=16'd0,F_Ver_H_51=16'd0;
reg		[15:0]	F_workmode_60=16'd0,F_OutLim_DAB_60=16'd0,F_Kp_60=16'd0,F_Ki_61=16'd0;
reg		[15:0]	F_IntDefault_60=16'd0,F_IntLimUp_61=16'd0,F_IntLimDn_70=16'd0,F_C02_bak_71=16'd0;
reg      [15:0]   F_VdcRef_70=16'd0,F_ShiftAngle_step_60=16'd0,F_DAB_OC_Cnt_61=16'd0;
///////////////////////local variable defination////////////////////////
wire		[3:0]		read_state_H,read_state_F;
reg		[15:0]	VdcChrgLmt,OCLmt;
reg					config_state;
reg					receive_en_H,receive_en_F;
reg		[15:0]	Shift_pwm_flg,HPWM_Rec_reg,HRec_reg,HCmd_Rec_reg;
reg 		[15:0]	DeadTime_IGBT,CarrierPeriod_IGBT,MinPulse_IGBT,OVLmt,LVLmt,Ver_L,Ver_H,workmode,SiC_NTC_max_H;
reg 		[15:0]	Vbus_ins,H_ModuleFlt_L,IGBT_NTC_max,ModuleFlt_L_bak,syn_flag,VCmd_IGBT,Vdc_H;
wire					LCfgSt1,LCfgSt2,LCfgSt;
reg		[5:0]		write_state;
reg 		[15:0]	MinPulse_DAB,DeadTime_DAB,TempLmt_DAB,CarrierPeriod_DAB,OutLim_DAB,TempLmt_IGBT,SiC_H_NTC_max,V_bus_avg;
reg 		[15:0]	ModuleST_H,ModuleST_L_bak,ShiftAngle_IGBT,ShiftAngle_step,DAB_OC_Cnt;
reg 		[15:0]   H_C01_bak_31 , H_C02_bak_31,F_C01_bak_31,F_C02_bak_31,F_C03_bak_31,F_C01_bak_61,H_IntLimUp_61, H_IntDefault_60,H_SiC_NTC_max_H_11;
/////////////////////////////read seq////////////////////////
Read_seq H_voltage (
					.clk_100MHz(clk_100MHz),              	//read sequence of high voltage side
					.rst_n(rst_n),
					.rst_s(rst_s),
					.RXrdy(RXrdy_H),//上电复位							
					.read_state(read_state_H),
					.RxFIFORead(RxFIFORead_H),
					.Down_Comm(Down_Comm_H)
				);
				
Read_seq Fiber_board (
					.clk_100MHz(clk_100MHz),              	//read sequence of fiber board
					.rst_n(rst_n),
					.rst_s(rst_s),
					.RXrdy(RXrdy_F),//上电复位							
					.read_state(read_state_F),
					.RxFIFORead(RxFIFORead_F),
					.Down_Comm(Down_Comm_F)
				);
//////////////////////write seq of both side/////////////////////
//after rst count increase to 40
always@(posedge clk_100MHz)
begin
	if(!rst_n)
		write_state	<= 6'd0;
	else if(Triangle_wave == 16'd3025)  //after reception from high voltage side, start a send3030
		write_state	<= 6'd0;
	else if(write_state	>= 6'd40)
		write_state	<= 6'd40;
	else 
		write_state	<= write_state + 6'd1;
end	
//-----------------------------------------------------------------
always@(posedge clk_100MHz )
begin
	if((write_state >= 6'd1) && (write_state <= 6'd9)) 
	begin
		TxFIFOWrite_H			<=	1'd1;  //write 10 cycle 
		TxFIFOWrite_F			<=	1'd1; 	
	end	
	else 
	begin
		TxFIFOWrite_H			<=	1'd0; 
		TxFIFOWrite_F			<=	1'd0; 	
	end	
end	

always@(posedge clk_100MHz )
begin
	if((write_state >= 6'd10) && (write_state <= 6'd30))
	begin
		TxCMD_H			<=	1'd1;  //after write set high 20 cycle
		TxCMD_F			<=	1'd1; 		
	end
	else 
	begin
		TxCMD_H			<=	1'd0; 
		TxCMD_F			<=	1'd0; 		
	end
end
				
//suffix x0 means number x low 16 bits, suffix x1 means nuber x high 16	bits. x ranges from 1~8.		
//suffix _H means parameter for High voltage side, suffix _L means parameter for Low voltage side.
//prefix H_ means data form High voltage side, prefix F_ means data from fiber board side.	
///////////////////////read form high voltage side//////////////////////////////////////
reg		[15:0]  H_IntLimDn_70 , H_C02_bak_71, H_C01_bak_70, H_C01_bak_71,H_Vbus_avg_70, H_bak_71;
always@(posedge clk_100MHz)
begin 
	case(read_state_H)
	4'd5:	begin
				H_pack_age_10			   	<=	rx_buff_H[15:0];			//存储包头
				if(rx_buff_H[15:0]==16'd02)									//包头 02 配置数据 后7组配置数据
					H_MinPulse_DAB_11			<=	rx_buff_H[31:16];			//配置DAB最小脉宽
				else if(rx_buff_H[15:0]==16'd01)								//包头 01 配置数据 前7组配置数据
					H_MinPulse_IGBT_11		<=	rx_buff_H[31:16];			//配置IGBT最小脉宽			
				else               
					H_pass_cmd_11 				<= rx_buff_H[31:16];				   
			end			
	4'd6:	begin 
				if(H_pack_age_10 == 16'd02)									//包头 02 配置数据 后7组配置数据
				begin
					H_DeadTime_MOS_20		  	<= rx_buff_H[15:0];			//DAB-MOS死区时间
					H_CarrierPeriod_MOS_21	<= rx_buff_H[31:16];			//DAB载波周期
				end	
				else if(H_pack_age_10 == 16'd01) 
				begin
					H_DeadTime_IGBT_20		<= rx_buff_H[15:0];			//H桥-IGBT死区时间
					H_CarrierPeriod_IGBT_21	<= rx_buff_H[31:16];			//H桥载波周期	
				end	
				else if(rx_buff_H[15:0] == 16'h0099)
				begin
					if(H_pack_age_10 == 16'h2222)
						H_workmode_60				<=	rx_buff_H[15:0];			//工作模式		
				end
				else if(F_workmode_60 == 16'h0066)				
				begin
				   H_IGBT_NTC_max_20	 		<=	rx_buff_H[15:0];			//IGBT模块最大温度
					H_SiC_H_NTC_max_21      <= rx_buff_H[31:16];			//DAB模块最大温度
					H_workmode_60				<=	16'h0;	
				end				
			end	 
	4'd7:	begin 
				if(H_pack_age_10==16'd02)										
				begin
					H_FltDisb_L_30				<=	rx_buff_H[15:0];			//配置低压侧故障屏蔽字
					H_C02_bak_31				<=	rx_buff_H[31:16];			
				end
				else if(H_pack_age_10==16'd01)								
				begin
					H_FltDisb_H_30				<=	rx_buff_H[15:0];			//配置高压侧故障屏蔽位0=Enable, 1=Disable fault
					H_C01_bak_31				<= rx_buff_H[31:16];				
				end
				else
				begin
					H_Vbus_notch_30			<=	rx_buff_H[15:0];			//高压侧母线电压陷波值
					H_ModuleFlt_L_31			<=	rx_buff_H[31:16];			//高压侧返回的状态字，在7&8位增加NTC过温
				end
			end	  
	4'd8: begin
				if(H_pack_age_10==16'd02)										
				begin
					H_OC1Lmt_40					<=	rx_buff_H[15:0];			//DAB电感电流过流门限
					H_Shift_pwm_flg_41		<=	rx_buff_H[31:16];			//移相模式选择			
				end 
				else if(H_pack_age_10==16'd01)
				begin
					H_OVLmt_40					<=	rx_buff_H[15:0];			//高压侧母线过压门限
					H_LVLmt_41					<=	rx_buff_H[31:16];			//高压侧母线欠压门限				
				end
				else 
				begin
					//if((H_pack_age_10==16'h1111)||(H_pack_age_10==16'haaaa)||(H_pack_age_10==16'h5555))	
					//begin
						H_DutyRatio_40			<=	rx_buff_H[15:0];			//DAB占空比
					//end				
					H_VdcRef_41					<=	rx_buff_H[31:16];			//DAB控制高压侧电压指令
				end
			end
	4'd9:	begin
				if(H_pack_age_10==16'd02)										
				begin
					H_TempLmt_DAB_50			<=	rx_buff_H[15:0];			//配置DAB过温值
					H_Ver_L_51					<=	rx_buff_H[31:16];			//配置低压侧版本号
				end  
				else if(H_pack_age_10==16'd01)
				begin
					H_TempLmt_IGBT_50			<=	rx_buff_H[15:0];			//配置IGBT过温值
					H_Ver_H_51					<=	rx_buff_H[31:16];			//配置高压侧版本号			
				end
				else 
				begin
					if(H_startmode)
						H_Vdc_L_50				<=	rx_buff_H[15:0];			//低压侧电压
					else if(L_startmode)
						H_Vbus_ins_50			<=	rx_buff_H[15:0];
					H_Vbus_avg_51				<=	rx_buff_H[31:16];			//高压侧母线电压平均值
				end
			end	
	4'd10:begin
				if(H_pack_age_10 == 16'd02)									//包头 01 配置数据 前7组配置数据
				begin
//				   H_IntDefault_60			<=	rx_buff_H[15:0];			//配置PI积分初值	
//				   H_IntLimUp_61				<=	rx_buff_H[31:16];			//积分输出上限	
				   H_ShiftAngle_step_60		<=	rx_buff_H[15:0];			//低压侧内移相步长
				   H_DAB_OC_Cnt_61			<=	rx_buff_H[31:16];			//DAB过流判断计数值		
				end		
				else if(H_pack_age_10 == 16'd01)								//包头 02 配置数据 后7组配置数据
				begin
//					H_workmode_60 				<= rx_buff_H[15:0];
					H_OutLim_DAB_61			<=	rx_buff_H[31:16];			//PI输出上限
				end  
				else 
				begin
					H_ModuleFlt_H_60			<=	rx_buff_H[15:0];			//高压侧故障字
					H_ModuleST_H_61			<=	rx_buff_H[31:16];			//高压侧状态字
				end
			end	
	4'd11:begin  
				if(H_pack_age_10 == 16'd02)									
				begin
				  H_IntLimDn_70				<=	rx_buff_H[15:0];			//积分输出下限
				  H_C02_bak_71					<=	rx_buff_H[31:16];		  	//预留
				end
				else if(H_pack_age_10 == 16'd01)								
				begin
				  H_C01_bak_70					<=	rx_buff_H[15:0];			//预留
				  H_C01_bak_71					<=	rx_buff_H[31:16];			//预留
				end  
				else 
				begin
					H_Kp_70						<=	rx_buff_H[15:0];			//PI-Kp
					H_Ki_71						<=	rx_buff_H[31:16];			//PI-Ki
				end
			end
	4'd12:begin
				if((rx_buff_H[15:0] == check_H_1) && (rx_buff_H[31:16] == check_H_2))
					receive_en_H				<= 1'd1;
				else
					receive_en_H				<= 1'd0; 
			end	
	4'd13:		
			begin
				receive_en_H <= 1'd0;
			end	
	endcase
end

///////////////////////////////////read from fiber board///////////////////////////
reg [15:0] F_C01_bak_70,F_C01_bak_71;
always@(posedge clk_100MHz)
begin 
	case(read_state_F)
	4'd5:	begin
				F_pack_age_10					<=rx_buff_F[15:0];			//存储包头	
				if(rx_buff_F[15:0] == 16'd02)									//包头 02 配置数据 后7组配置数据
					F_MinPulse_DAB_11			<=	rx_buff_F[31:16];			//配置DAB最小脉宽
				else if(rx_buff_F[15:0] == 16'd01)							//包头 01 配置数据 前组配置数据
					F_MinPulse_IGBT_11		<=	rx_buff_F[31:16];			//配置IGBT最小脉宽
				else                      
					F_ShiftAngle_IGBT_11 	<= rx_buff_F[31:16];			//H桥移相角
			end			
	4'd6:	begin 
				if(F_pack_age_10 == 16'd02)									
				begin
					F_DeadTime_DAB_20		  	<= rx_buff_F[15:0];			//DAB死区时间
					F_CarrierPeriod_DAB_21	<= rx_buff_F[31:16];			//DAB载波周期
				end	
				else if(F_pack_age_10 == 16'd01) 
				begin
					F_DeadTime_IGBT_20		<= rx_buff_F[15:0];			//H桥死区时间
					F_CarrierPeriod_IGBT_21	<= rx_buff_F[31:16];			//H桥载波周期	
				end	
				else 
				begin
					F_pass_cmd_20	 			<=	rx_buff_F[15:0];			//旁路命令
					F_VCmd_IGBT_21       	<= rx_buff_F[31:16];			//H桥调制度
				end				
			end	 
	4'd7:	begin 
				if(F_pack_age_10==16'd02)										//包头 02 配置数据 后7组配置数据
				begin
					F_FltDisb_L_30				<=	rx_buff_F[15:0];			//配置低压侧故障屏蔽字
					F_C02_bak_31				<=	rx_buff_F[31:16];			//预留
				end	
				else if(F_pack_age_10==16'd01)								//包头 01 配置数据 前7组配置数据
				begin
					F_FltDisb_H_30				<=	rx_buff_F[15:0];			//配置故障屏蔽位0=Enable, 1=Disable fault
					F_C01_bak_31				<= rx_buff_F[31:16];
				end
				else 
				begin
					F_C03_bak_31				<=	rx_buff_F[15:0];			//预留
					F_syn_flag_31				<=	rx_buff_F[31:16];			//H桥载波同步标志
				end
		  end	  
	4'd8: begin
				if(F_pack_age_10==16'd02)										//包头 02 配置数据 后7组配置数据
				begin
					F_OC1Lmt_40					<=	rx_buff_F[15:0];			//过流门限
					F_Shift_pwm_flg_41		<=	rx_buff_F[31:16];			//DAB移相控制字		
				end 
				else if(F_pack_age_10==16'd01)
				begin
					F_OVLmt_40					<=	rx_buff_F[15:0];			//过压门限
					F_LVLmt_41					<=	rx_buff_F[31:16];			//欠压门限				
				end
				else 
				begin
				   F_DutyRatio_40	 			<=	rx_buff_F[15:0];			//DAB占空比				
					F_VdcChrgLmt_41			<=	rx_buff_F[31:16];			//充电门限
				end
			end
	4'd9:	begin
				if(F_pack_age_10==16'd02)										//包头 02 配置数据 后7组配置数据
				begin
					F_TempLmt_DAB_50			<=	rx_buff_F[15:0];			//配置DAB模块过温值
					F_Ver_L_51					<=	rx_buff_F[31:16];			//低压侧软件版本号
				end  
				else if(F_pack_age_10==16'd01)
				begin
					F_TempLmt_IGBT_50			<=	rx_buff_F[15:0];			//配置IGBT模块过温值
					F_Ver_H_51					<=	rx_buff_F[31:16];			//高压侧软件版本号
				end
				else 
				begin
					F_Vdc_L_50					<=	rx_buff_F[15:0];			//低压侧电压
					F_Vdc_H_51					<=	rx_buff_F[31:16];			//高压侧电压
				end
			end	
	4'd10:begin
			if(F_pack_age_10 == 16'd02)											//包头 01 配置数据 前7组配置数据
				begin
	//				F_IntDefault_60			<=	rx_buff_F[15:0];				//配置PI积分初值	
	//				F_IntLimUp_61				<=	rx_buff_F[31:16];			//积分输出上限
					F_ShiftAngle_step_60		<=	rx_buff_F[15:0];			//低压侧内移相步长
					F_DAB_OC_Cnt_61			<=	rx_buff_F[31:16];				//DAB过流判断计数值
				end		
			else if(F_pack_age_10 == 16'd01)									//包头 02 配置数据 后7组配置数据
				begin
					F_OutLim_DAB_60	 		<= rx_buff_F[15:0];					//DAB-PI输出限幅值
					F_C01_bak_61 			   <=	rx_buff_F[31:16];			//预留				
				end  
			else 
				begin
					F_Kp_60						<=	rx_buff_F[15:0];			//PI-Kp
					F_Ki_61		      		<=	rx_buff_F[31:16];				//PI-Ki
				end
			end	
	4'd11:begin
			if(F_pack_age_10 == 16'd02)									//包头 02 配置数据 后7组配置数据
				begin
					F_IntLimDn_70				<=	rx_buff_F[15:0];			//积分输出下限
					F_C02_bak_71				<=	rx_buff_F[31:16];
				end  	
			else if(F_pack_age_10 == 16'd01)								//包头 01 配置数据 前7组配置数据
				begin
					F_C01_bak_70				<=	rx_buff_F[15:0];			//预留
					F_C01_bak_71				<=	rx_buff_F[31:16];			//预留
				end
			else 
				begin
					F_VdcRef_70					<=	rx_buff_F[15:0];			//DAB控制高压侧电压指令
					if((F_pack_age_10 == 16'h2222)||(F_pack_age_10 == 16'h0000))//0066 is start from low side
					begin
						if(rx_buff_F[31:16] == 16'h0066)
							F_workmode_60			<=	rx_buff_F[31:16];	
						else if(rx_buff_F[31:16] == 16'h0099)
							F_workmode_60 			<= 16'h0;//F_workmode_60;				//工作模式
					end
				end
			end
	4'd12:begin
				//if((rx_buff_F[15:0] == check_F_1) && (rx_buff_F[31:16] == check_F_2))
					receive_en_F				<= 1'd1;
				//else
				//	receive_en_F				<= 1'd0; 
			end	
	4'd13:		
			begin
				receive_en_F <= 1'd0;
			end	
	endcase
end


/////////////////////////////data process////////////////////////////////////
//power on initiation is not necessary for control parameter and configure parameter//// 
always@(posedge clk_100MHz)
begin
	if(config_state)
	begin
		if(H_startmode && receive_en_H)
		begin
			MinPulse_DAB 			<=		H_MinPulse_DAB_11;
			MinPulse_IGBT 			<=		H_MinPulse_IGBT_11;
			DeadTime_DAB		  	<=		H_DeadTime_MOS_20;
			DeadTime_IGBT			<= 	H_DeadTime_IGBT_20;
			CarrierPeriod_DAB		<=		H_CarrierPeriod_MOS_21;
			CarrierPeriod_IGBT	<=		H_CarrierPeriod_IGBT_21;
			FltDisb_H      	   <=		H_FltDisb_H_30;
			FltDisb_L      	   <=		H_FltDisb_L_30;
			OCLmt         	      <=		H_OC1Lmt_40;
			Shift_pwm_flg  		<=		H_Shift_pwm_flg_41;
			OVLmt          		<=		H_OVLmt_40;
			LVLmt          		<=		H_LVLmt_41;
			TempLmt_IGBT      	<=		H_TempLmt_IGBT_50;
			Ver_L          		<=		H_Ver_L_51;
			TempLmt_DAB      		<=		H_TempLmt_DAB_50;
			Ver_H          		<=		H_Ver_H_51;
			OutLim_DAB     		<=		H_OutLim_DAB_61;	
			ShiftAngle_step     	<=		H_ShiftAngle_step_60;
			DAB_OC_Cnt     		<=		H_DAB_OC_Cnt_61;
		end
		else if(L_startmode && receive_en_F)
		begin
			MinPulse_DAB 			<=		F_MinPulse_DAB_11;
			MinPulse_IGBT 			<=		F_MinPulse_IGBT_11;
			DeadTime_DAB  			<=		F_DeadTime_DAB_20;
			DeadTime_IGBT			<=		F_DeadTime_IGBT_20;
			CarrierPeriod_IGBT	<=		F_CarrierPeriod_IGBT_21;
			CarrierPeriod_DAB		<=		F_CarrierPeriod_DAB_21 ;
			FltDisb_H      		<=		F_FltDisb_H_30;
			FltDisb_L      		<=		F_FltDisb_L_30;
			OCLmt         		   <=		F_OC1Lmt_40;
			Shift_pwm_flg  		<=		F_Shift_pwm_flg_41;
			OVLmt          		<=		F_OVLmt_40;
			LVLmt          		<=		F_LVLmt_41;
			TempLmt_IGBT      	<=		F_TempLmt_IGBT_50;
			Ver_L          		<=		F_Ver_L_51;
			TempLmt_DAB      		<=		F_TempLmt_DAB_50;
			Ver_H          		<=		F_Ver_H_51;
			OutLim_DAB     		<=		F_OutLim_DAB_60;
			ShiftAngle_step     	<=		F_ShiftAngle_step_60;
			DAB_OC_Cnt     		<=		F_DAB_OC_Cnt_61;		
		end
	end
	else
	begin
		MinPulse_DAB 			<=		MinPulse_DAB; 		
		MinPulse_IGBT 			<=		MinPulse_IGBT; 		
		DeadTime_IGBT  		<=		DeadTime_IGBT;  	
		DeadTime_DAB		  	<=		DeadTime_DAB;		
		CarrierPeriod_IGBT	<=		CarrierPeriod_IGBT;
		CarrierPeriod_DAB		<=		CarrierPeriod_DAB;	
		FltDisb_H      		<=		FltDisb_H;      	
		FltDisb_L      		<=		FltDisb_L;      	
		OCLmt         			<=		OCLmt;         		
		Shift_pwm_flg  		<=		Shift_pwm_flg;  	
		OVLmt          		<=		OVLmt;          	
		LVLmt          		<=		LVLmt;          	
		TempLmt_IGBT      	<=		TempLmt_IGBT;      
		Ver_L          		<=		Ver_L;          	
		TempLmt_DAB      		<=		TempLmt_DAB;      	
		Ver_H          		<=		Ver_H;          	   	
		OutLim_DAB     		<=		OutLim_DAB; 
		if(pack_age == 16'h4444)
			begin
				ModuleFlt_H_bak	   <=		16'h0000;
				ModuleST_H				<= 	16'h0000;
				H_ModuleFlt_L			<=		16'h0000;
			end
		else
			begin
				ModuleFlt_H_bak	   <=		ModuleFlt_H_bak;
				ModuleST_H				<= 	ModuleST_H;
				H_ModuleFlt_L			<=		H_ModuleFlt_L;//由高压侧返回，添加了高压侧故障位
			end
		if(L_startmode && receive_en_F)
		begin
			ShiftAngle_IGBT		<=		F_ShiftAngle_IGBT_11;
			pass_cmd 				<= 	F_pass_cmd_20;				
			VCmd_IGBT				<=		F_VCmd_IGBT_21;
			syn_flag					<=		F_syn_flag_31;
			DutyRatio 				<= 	F_DutyRatio_40;			
			VdcChrgLmt 				<= 	F_VdcChrgLmt_41;			
			Vdc_L						<= 	F_Vdc_L_50;					
			Vdc_H						<= 	F_Vdc_H_51;					
			Kp         				<=  	F_Kp_60;						
			Ki          			<=  	F_Ki_61;						
			VdcRef      			<=  	F_VdcRef_70;
		end
		else if(receive_en_H)
		begin
			if(H_startmode)
			begin
				pass_cmd 				<= 	H_pass_cmd_11;				
				DutyRatio 				<= 	H_DutyRatio_40;			
				VdcRef      			<=  	H_VdcRef_41;						
				Vdc_L						<= 	H_Vdc_L_50;					
				Kp         				<=  	H_Kp_70;						
				Ki          			<=  	H_Ki_71;						
			end
			IGBT_NTC_max			<=  	H_IGBT_NTC_max_20;	
			SiC_H_NTC_max			<=    H_SiC_H_NTC_max_21;
			Vbus_notch				<=		H_Vbus_notch_30;
			Vbus_avg				   <=		H_Vbus_avg_51;
			ModuleFlt_H_bak	   <=		H_ModuleFlt_H_60;
			ModuleST_H				<= 	H_ModuleST_H_61;
			H_ModuleFlt_L			<=		H_ModuleFlt_L_31;//由高压侧返回，添加了高压侧故障位
			if(L_startmode)
				Vbus_ins				<=		H_Vbus_ins_50;
			else
				Vbus_ins				<=		H_Vbus_notch_30;
		end
	end	
end
		
//0x1111 run; 0x2222 stop; 0x4444 reset; 0x5555 H-bridge control; 0x6666 DAB control; 0x8888 config; 0xAAAA charge; 
//workmode = 0Xxx66 low voltage start; workmode = 0Xxx99 high voltage; xx IS RESERVED FOR FULL/ HALF BRIDGE PWM
always@(posedge clk_100MHz)
begin
	if(L_startmode)
		begin		 
			if(((F_pack_age_10==16'h1111) || (F_pack_age_10==16'h5555) || (F_pack_age_10==16'haaaa)) 
				&& ((ModuleFlt_L_bak!=16'd0) || (ModuleFlt_H!=16'd0)))
				begin
					pack_age 	<= 16'h2222;
				end
		   else
				begin
					pack_age 	<= F_pack_age_10;
				end
		end
	else if(H_startmode)
		 begin
			if(((H_pack_age_10==16'h1111) || (H_pack_age_10==16'h5555) || (H_pack_age_10==16'haaaa)) 
				&& ((ModuleFlt_L_bak!=16'd0) || (ModuleFlt_H!=16'd0)))
				begin
					pack_age 	<= 16'h2222;
				end
			else
				begin

					pack_age 	<= H_pack_age_10;
				end
		 end
	else
		begin
			if((F_pack_age_10==16'h4444) || (H_pack_age_10==16'h4444))
				pack_age 	<= 16'h4444;
			else
				pack_age 	<= 16'h2222;//16'd0;//pack_age;
		end
end
	
always@(posedge clk_100MHz)
begin
	if((pack_age == 16'd01)||(pack_age == 16'd02))
		config_state	<=1'd1;
	else   
		config_state	<=1'd0;
end
	
always@(posedge clk_100MHz)
begin
	if(!rst_n)
		begin
			L_startmode <= 1'b0;
			H_startmode <= 1'b0;		
		end
	//else if((F_workmode_60[7:0] == 8'h66)||(H_workmode_60[7:0] == 8'h66))
	else if((F_workmode_60[7:0] == 8'h66)&&(H_workmode_60[7:0] != 8'h99))
	   begin
			L_startmode <= 1'b1;
			H_startmode <= 1'b0;
		end
	//else if((H_workmode_60[7:0] == 8'h99)||(F_workmode_60[7:0] == 8'h99))
	else if((H_workmode_60[7:0] == 8'h99)&&(F_workmode_60[7:0] != 8'h66))
	   begin
			L_startmode <= 1'b0;
			H_startmode <= 1'b1;		
	   end	
	else
	   begin
		   L_startmode <= 1'b0;
		   H_startmode <= 1'b0;		
	   end	
end


always@(posedge clk_100MHz)
begin
	if((!rst_n)||(!rst_s))
		startconfig_err <= 1'd0;	
	else if(((F_workmode_60[7:0]== 8'h66) && (H_workmode_60[7:0]== 8'h99))
			|| ((~L_startmode & ~H_startmode)
			&&((pack_age==16'h1111) || (pack_age==16'h5555) || (pack_age==16'haaaa))))
		startconfig_err <= 1'd1;
end

// DAB output limitation is necessary, should not exceed 666(empirical value)
always@(posedge clk_100MHz)//一个周期
begin
	if(OutLim_DAB >= 16'd666)
		OutLim_DAB_out <= 16'd666;
	else if(OutLim_DAB <= 16'd40)
		OutLim_DAB_out <= 16'd40;
	else
		OutLim_DAB_out <= OutLim_DAB;
end

always@(posedge clk_100MHz)//一个周期
	OutLim_DAB_out_N  <= (~OutLim_DAB_out) + 1'd1;	 
	
always@(posedge clk_100MHz)
begin
	if(MinPulse_DAB <= 16'd80)
		MinPulse_DAB_out <= 16'd80;
	else
		MinPulse_DAB_out <= MinPulse_DAB;
end

always@(posedge clk_100MHz)
begin
	if(DeadTime_DAB <= 16'd40)
		DeadTime_DAB_out <= 16'd40;
	else
		DeadTime_DAB_out <= DeadTime_DAB;
end

always@(posedge clk_100MHz)
begin
	if(ShiftAngle_step <= 16'd1)
		ShiftAngle_step_out <= 16'd1;
	else if(ShiftAngle_step >= 16'd40)
		ShiftAngle_step_out <= 16'd40;
	else
		ShiftAngle_step_out <= ShiftAngle_step;
end

always@(posedge clk_100MHz)
begin
	if(DAB_OC_Cnt <= 16'd1)
		DAB_OC_Cnt_out <= 16'd1;
	else if(DAB_OC_Cnt >= 16'd10)
		DAB_OC_Cnt_out <= 16'd10;
	else
		DAB_OC_Cnt_out <= DAB_OC_Cnt;
end


always@(posedge clk_100MHz)
begin
	if((TempLmt_DAB >= 16'd90)||(TempLmt_DAB == 16'd0))
		TempLmt_DAB_out <= 16'd190;//TempLmt_DAB配置为实际值，TempLmt_DAB_out叠加100°偏置
	else
		TempLmt_DAB_out <= TempLmt_DAB + 16'd100;
end

always@(posedge clk_100MHz)
begin
	if(OCLmt == 16'd0)
		OCLmt_out <= 16'd4000;//DAB过流值用AD值(IlkAbs已减零偏2407)判断
	else
		OCLmt_out <= OCLmt;
end

always@(posedge clk_100MHz)
begin
	if(CarrierPeriod_DAB <= 16'd5000)
		CarrierPeriod_DAB_out <= 16'd5000;
	else
		CarrierPeriod_DAB_out <= CarrierPeriod_DAB;
end	
	
always@(posedge clk_100MHz)//一个周期
begin
	if((pack_age == 16'haaaa) && L_startmode)									
		begin
			if(Vbus_avg >= 12'd850)
				charge_disable  <= 1'd1;	
			else if(Vbus_avg <= 12'd800)
				charge_disable  <= 1'd0;
		end
	else
		charge_disable  <= 1'd0;
end				

//assign  charge_disable = (charge_fail | charge_over);//充电过压或充电失败(未检测到Vdc_H)均不允许再充电

reg [31:0] charge_cnt;

always@(posedge clk_100MHz)
begin
	if((!rst_n)||(!rst_s))
		charge_cnt <= 32'd0;
	else if(charge_cnt >= 32'd2000_000_00)
		charge_cnt <= 32'd2000_000_00;//低压侧小脉冲充电后，高压侧电压小于200V维持2s
	else if((pack_age == 16'haaaa) && L_startmode && (Vbus_avg < 12'd200))
		charge_cnt <= charge_cnt + 1'd1;
	else
		charge_cnt <= charge_cnt;
end

//低压侧启动小脉冲充电超过2秒，高压侧电压＜200V，报充电失败
always@(posedge clk_100MHz)
begin
	if((!rst_n)||(!rst_s))
		charge_fail <= 1'd0;
	else if(charge_cnt >= 32'd2000_000_00)
		charge_fail <= 1'd1;
	else
		charge_fail <= charge_fail;
end

always@(posedge clk_100MHz)
begin
	if(L_startmode)
		ModuleFlt_L_bak		<= 	{ModuleFlt_L[15:8],H_ModuleFlt_L[7:6],ModuleFlt_L[5:0]};//bit7,bit8由高压侧添加DAB高压侧模块过温故障(NTC3-NTC4)
	else
		ModuleFlt_L_bak		<=		ModuleFlt_L;//H_ModuleFlt_L:综合了高压侧故障位。高压侧启动，ModuleFlt_L直接由高压侧上传
end

assign	LCfgSt1		=	(MinPulse_IGBT != 16'd0)?
								((DeadTime_IGBT != 16'd0)?
									((CarrierPeriod_IGBT != 16'd0)?
										(((FltDisb_H == F_FltDisb_H_30)|(FltDisb_H == H_FltDisb_H_30))?
											((OVLmt != 16'd0)?
												((LVLmt != 16'd0)?
													((TempLmt_IGBT !=16'd0)?
														((Ver_H !=16'd0)?
															((OutLim_DAB != 16'd0)?1'd1
																:1'd0)
																:1'd0)
																:1'd0)
																:1'd0)
																:1'd0)
																:1'd0)
																:1'd0)
																:1'd0)
																:1'd0;
							
assign	LCfgSt2		 =	(MinPulse_DAB != 16'd0)?
								((DeadTime_DAB != 16'd0)?
									((CarrierPeriod_DAB != 16'd0)?
										(((FltDisb_L == F_FltDisb_L_30)|(FltDisb_L == H_FltDisb_L_30))?
											((OCLmt != 16'd0)?
												((Shift_pwm_flg != 16'd0)?
													((Ver_L == ver)?               //((Ver_L !=16'd0)?
														((ShiftAngle_step != 16'd0)?
															((DAB_OC_Cnt != 16'd0)?
																((TempLmt_DAB !=16'd0)?1'd1
																	:1'd0)
																	:1'd0)
																	:1'd0)
																	:1'd0)
																	:1'd0)
																	:1'd0)
																	:1'd0)
																	:1'd0)
																	:1'd0)
																	:1'd0;
																
assign	LCfgSt 	= LCfgSt1 & LCfgSt2;
//assign	ModuleST_H_bak = {ModuleST_H[15:8],LCfgSt,ModuleST_H[6:0]};//there's no need
assign	ModuleST_L_bak = {ModuleST_L[15:8],LCfgSt,ModuleST_L[6],LCfgSt,ModuleST_L[4:0]};//第8位在光纤板重新判断置位


/*****************************write data to Fiber board**********************************************/ 
//dot table send to fifo
always@(posedge clk_100MHz ) 	
begin
	case(write_state)
	4'd1:	begin
				if(pack_age == 16'd01)
					tx_buff_F		   <=	{MinPulse_IGBT,pack_age};								
				else if(pack_age == 16'd02)
					tx_buff_F		   <=	{MinPulse_DAB,pack_age};								
				else
					tx_buff_F			<= {SiC_H_NTC_max,IGBT_NTC_max};
					
			end	  
	4'd2:	begin
				if(pack_age == 16'd01)
					tx_buff_F			<=	{CarrierPeriod_IGBT,DeadTime_IGBT};						 
				else if(pack_age == 16'd02)
					tx_buff_F			<=	{CarrierPeriod_DAB,DeadTime_DAB};						 
				else
					tx_buff_F			<= {Vbus_ins,SiC_NTC_max_L};//{Vbus_notch,SiC_NTC_max_L};				
			end
	4'd3:	begin
				if(pack_age==16'd01)
					tx_buff_F			<=	{F_C01_bak_31,FltDisb_H};									 
				else if(pack_age==16'd02)
					tx_buff_F			<=	{F_C02_bak_31,FltDisb_L};	
				else
					tx_buff_F			<= {16'd0,Vbus_avg};	
	            
			end  
	4'd4:	begin
				if(pack_age==16'd01)
					tx_buff_F			<=	{LVLmt,OVLmt};													
				else if(pack_age==16'd02)
					tx_buff_F			<=	{Shift_pwm_flg,OCLmt};	
				else
					tx_buff_F			<= {{4'd0,IlkAbs},16'd0};
           				
			end 
	4'd5:	begin
				if(pack_age == 16'd01)
					tx_buff_F			<=	{Ver_H,TempLmt_IGBT};					 
				else if(pack_age == 16'd02)
					tx_buff_F			<=	{ver,TempLmt_DAB};//Ver_L
				else
					tx_buff_F			<= {ModuleST_H,ModuleFlt_H};	 //ModuleFlt_H-包含了低压侧接收高压侧通信故障bit0               					
			end                                                   
	4'd6:	begin
				if(pack_age == 16'd01)
					tx_buff_F			<=	{F_C01_bak_61,OutLim_DAB};						 
				else if(pack_age == 16'd02)
					tx_buff_F			<=	{DAB_OC_Cnt,ShiftAngle_step};//{F_IntLimUp_61,F_IntDefault_60};	
				else
					tx_buff_F			<= {ModuleST_L_bak,ModuleFlt_L_bak};	//ModuleFlt_L_bak综合了高压侧两个故障位					
			end 	                                                         //ModuleST_L_bak增加了低压侧配置状态(包含全部配置量判断)	
	4'd7:	begin
				if(pack_age==16'd01)
					tx_buff_F			<=	{F_C01_bak_71,F_C01_bak_70};						 
				else if(pack_age==16'd02)
					tx_buff_F			<=	{F_C02_bak_71,F_IntLimDn_70};	
				else
					tx_buff_F			<= {VdcRef,DlyAgl_out};
					
			end 	  
	4'd8:	begin
				  tx_buff_F				<= {VCmd_IGBT,DutyRatio_L};		  
			end	
	endcase
end	



//////////////////////////write data to high voltage board///////////////////////////////////
always@(posedge clk_100MHz )
begin
	case(write_state)
	4'd1:	begin
				if(pack_age == 16'd01)
					tx_buff_H		   <=	{MinPulse_IGBT,pack_age};								 
				else if(pack_age == 16'd02)
					tx_buff_H		   <=	{MinPulse_DAB,pack_age};
				else
					tx_buff_H		   <=	{SiC_NTC_max_L,pack_age};				
			end	  
	4'd2:	begin
				if(pack_age == 16'd01)
					tx_buff_H			<=	{CarrierPeriod_IGBT,DeadTime_IGBT};			 
				else if(pack_age == 16'd02)
					tx_buff_H			<=	{CarrierPeriod_DAB,DeadTime_DAB};
				else
					tx_buff_H		   <=	{VCmd_IGBT,pass_cmd};						
			end
	4'd3:	begin
				if(pack_age==16'd01)
					tx_buff_H			<=	{16'd0,FltDisb_H};					  
				else if(pack_age==16'd02)
					tx_buff_H			<=	{16'd0,FltDisb_L};
				else 
					tx_buff_H			<=	{syn_flag,ShiftAngle_IGBT};					
			end  
	4'd4:	begin
				if(pack_age==16'd01)
					tx_buff_H			<=	{LVLmt,OVLmt};							 
				else if(pack_age==16'd02)
					tx_buff_H			<=	{Shift_pwm_flg,OCLmt};
				else 
					tx_buff_H			<=	{DutyRatio,VdcChrgLmt};						
			end 
	4'd5:	begin
				if(pack_age == 16'd01)
					tx_buff_H			<=	{Ver_H,TempLmt_IGBT};					 
				else if(pack_age == 16'd02)
					tx_buff_H			<=	{Ver_L,TempLmt_DAB};
				else 
					tx_buff_H			<=	{Vdc_H,Vdc_L};					
			end 
	4'd6:	begin
				if(pack_age == 16'd01)
					tx_buff_H			<=	{OutLim_DAB,16'd0};						 
				else if(pack_age == 16'd02)
					tx_buff_H			<=	{DAB_OC_Cnt,ShiftAngle_step};//{16'd0,16'd0};
				else if(L_startmode)
				   tx_buff_H			<= {16'h6666,DlyAgl_out};
				else
					tx_buff_H			<=	{{4'd0,IlkAbs},DlyAgl_out};					
			end 	
	4'd7:	begin
				if(pack_age==16'd01)
					tx_buff_H			<=	{16'd0,16'd0};						 
				else if(pack_age==16'd02)
					tx_buff_H			<=	{16'd0,16'd0};		
				else 
					tx_buff_H			<=	{ModuleST_L_bak,ModuleFlt_L};		//ModuleST_L_bak增加了低压侧配置状态(包含全部配置量判断)				
			end 	                                                      //ModuleFlt_L-原始的低压侧故障字
	4'd8:	begin
				tx_buff_H				<= {check_H_2,check_H_1};
			end	
	endcase
end	

endmodule
