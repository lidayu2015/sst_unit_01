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

    
epp_rx_front  epp_rx_front_inst (
    .clk(clk),
    .nReset(nReset),
    .p_addr(p_addr),
    .data_type(data_type),
    .rx_rd_en(rx_rd_en[1]),
    .rx_data(rx_buff),
    .pack_age_10(pack_age_10)
    
  );
endmodule