module Read_seq (
								input             			clk_100MHz,              	//时钟
								input						rst_n,
								input 						rst_s,
								input						RXrdy,	//上电复位							
								output	reg 	[3:0]		read_state,
								output	reg			 		RxFIFORead,
								output	reg					Down_Comm
							   );		
reg	[15:0]	Down_Comm_cnt = 16'd0;

always@(posedge clk_100MHz)					//一个周期
begin
	if(!rst_n)
		begin
			read_state	<=	4'd0;
		end
	else  begin
		case(read_state)
		4'd0: begin
					RxFIFORead	<=	1'd0;
					read_state		<=	4'd1;
					Down_Comm_cnt	<=	16'd0;
					Down_Comm		<=	1'd0;
				end
		4'd1: begin
					if(RXrdy)												//可以读取
						begin	
							read_state			<=	4'd2;						//进入下一个状态
							RxFIFORead			<=	1'd0;						//
							Down_Comm			<=	1'd0;						//
						end
					else 
						begin
//							if(!rst_s)
//							begin
//								Down_Comm <= 1'd0;
//								Down_Comm_cnt  <= 16'd0;
//							end
							//else if(Down_Comm_cnt>16'd500_00)
							if(Down_Comm_cnt>16'd500_00)
								begin
									Down_Comm		<=	1'd1;						//大于500us报警
									read_state		<=	4'd0;
									//Down_Comm_cnt  <= 16'd500_01;
								end
							else 
								begin
									Down_Comm_cnt	<=Down_Comm_cnt+1'd1;	//通信计时
									Down_Comm		<=1'd0;
									read_state		<=4'd1;						//等待有效
								end
						end	
				end	 
		4'd2: begin  
					RxFIFORead		<=	1'd1;									//读取数据 
					read_state		<=	4'd3;  
				end
		4'd3: begin  
					RxFIFORead		<=	1'd1;									//读取数据  
					read_state		<=	4'd4;
				end
		4'd4: begin  
					RxFIFORead		<=	1'd1;									//读取数据
					read_state		<=	4'd5;		  
				end	
		4'd5: begin  
					RxFIFORead		<=	1'd1;									//读取数据
					read_state		<=	4'd6;
				end	
		4'd6: begin  
					RxFIFORead		<=	1'd1;									//读取数据 
					read_state		<=	4'd7;
				end	
		4'd7: begin  
					RxFIFORead		<=	1'd1;									//读取数据
					read_state		<=	4'd8;
				end	
		4'd8: begin  
					RxFIFORead		<=	1'd1;									//读取数据 
					read_state		<=	4'd9;
				end
		4'd9: begin  
					RxFIFORead		<=	1'd1;									//读取数据 
					read_state		<=	4'd10;
				end		
		4'd10: begin  
					RxFIFORead		<=	1'd1;									//读取数据 
					read_state		<=	4'd11;
				end
		4'd11: begin  
					RxFIFORead		<=	1'd1;									//读取数据 
					read_state		<=	4'd12;
				end
		4'd12: begin  
					RxFIFORead		<=	1'd1;									//读取数据 
					read_state		<=	4'd13;
				end
		4'd13: begin  
					RxFIFORead		<=	1'd0;									//读取数据
					read_state		<=	4'd14;								//进入下一轮接受数据
				end	 
		4'd14: begin  
					RxFIFORead		<=1'd0;									//读取数据
					if(RXrdy)												//等待Rxrdy[0]置低电平
						read_state	<=4'd14;									//等待
					else
						read_state	<=4'd0;									//进入下一轮接受数据
				end
		default:read_state<=4'd0;	
		endcase
	end
end
endmodule