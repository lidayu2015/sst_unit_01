module epp_rx_slip_reg (
    input clk,
    input nReset,
    input data_en,
    input [31:0] data_in,
    output reg [15:0] data_out0,
    output reg [15:0] data_out1
);
    always @(posedge clk or negedge nReset)begin
        if(!nReset) begin
            data_out0 <= 0;
            data_out1 <= 0;
        end
        else if(data_en) begin
            data_out0 <= data_in[15:0];
            data_out1 <= data_in[31:16];
        end

    end
endmodule