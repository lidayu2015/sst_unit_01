module epp_rx_driver(
    input clk,
    input rst_n,
    input  RXrdy,
    output reg [7:0] cfg_addr,
    output cfg_rd_en           //addr = 0的时候拉高
);

localparam IDLE = 0;
localparam RECEIVE = 1;
localparam RECEIVE_COUNT = 8; //10*32
reg cfg_rd;
reg[7:0] rx_addr_r;
reg[7:0] rx_addr;
wire[7:0] RECEIVE_cnt = rx_addr;
assign cfg_rd_en = cfg_rd;
reg[7:0] cmd_high_cnt;
reg [1:0] current_state, next_state;
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        current_state <= IDLE;
    end else begin
        current_state <= next_state;
    end
end
always @* begin
    case(current_state)
        IDLE: begin
            if(	RXrdy) begin
                next_state <= RECEIVE;
            end else begin
                next_state <= IDLE;
            end
        end
         RECEIVE: begin
            if(RECEIVE_cnt == RECEIVE_COUNT-1) begin
                next_state <= IDLE;
            end else begin
                next_state <= RECEIVE;
            end
        end
    endcase
    end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin            
        cfg_rd <= 1'b0;
        rx_addr <= 32'b0;
    end
    else if(current_state == RECEIVE) begin
        cfg_rd <= 1'b1;
        rx_addr <= rx_addr + 1;
    end
    else if(current_state == IDLE) begin
        if( RXrdy) begin
            cfg_rd <= 1'b1;
        end else begin
            cfg_rd <= 1'b0;
        end
        rx_addr <= 8'b0;
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        rx_addr_r <= 0;
        cfg_addr <= 0;
    end
    else begin
        rx_addr_r <= rx_addr;
        cfg_addr <= rx_addr_r;
    end
    
end
endmodule