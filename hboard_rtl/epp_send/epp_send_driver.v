module epp_send_driver(
    input clk,
    input rst_n,
    input start_signal,
    output reg[7:0] cfg_addr,
    output tx_rd_en,       //addr = 0的时候拉高
    output reg epp_cmd
);

wire start_signal ;
localparam IDLE = 0;
localparam SEND = 1;
localparam SEND_CMD = 2;
//发送次数
localparam SEND_COUNT = 7; //10*32
localparam CMD_HIGH_TIME = 4 ;
wire[7:0] send_cnt = cfg_addr;
reg cfg_rd;
assign tx_rd_en = cfg_rd;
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
            if(int_20K_pulse == 1'b1) begin
                next_state <=SEND;
            end else begin
                next_state <= IDLE;
            end
        end
         SEND: begin
            if(send_cnt == SEND_COUNT-1) begin
                next_state <= SEND_CMD;
            end else begin
                next_state <= SEND;
            end
        end
        SEND_CMD: begin
            if(cmd_high_cnt == CMD_HIGH_TIME-1) begin
                next_state <= IDLE;
            end else begin
                next_state <= SEND_CMD;
            end
        end
    endcase
    end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin            
        cfg_rd <= 1'b0;
        cfg_addr <= 32'b0;
        cmd_high_cnt <=8'b0;
        epp_cmd <= 1'b0;
    end
    else if(current_state == SEND) begin
        cfg_rd <= 1'b1;
        cfg_addr <= cfg_addr + 1;
        cmd_high_cnt <= 0;
        epp_cmd <= 1'b0;
    end
    else if(current_state == SEND_CMD) begin
        cfg_rd <= 1'b0;
        cfg_addr <= cfg_addr;
        cmd_high_cnt <= cmd_high_cnt + 1;
        epp_cmd <= 1'b1;
        
    end
    else if(current_state == IDLE) begin
        if(start_signal) begin
            cfg_rd <= 1'b1;
        end else begin
            cfg_rd <= 1'b0;
        end
        cfg_addr <= 8'b0;
        cmd_high_cnt <= 0;
        epp_cmd <= 1'b0;
    end
end



endmodule