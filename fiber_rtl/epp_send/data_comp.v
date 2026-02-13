module data_comp (
    input wire clk,
    input wire nReset,
    input wire data_en,
    input wire[15:0] data1,
    input wire[15:0] data2,
    output reg data_equal
);
reg data_en_r;
always @(posedge clk or negedge nReset) begin
    if (!nReset) begin
        data_en_r <= 1'b0;
    end
    else begin
        data_en_r <= data_en;
    end
end
always @(posedge clk or negedge nReset) begin
    if (!nReset) begin
        data_equal <= 1'b0;
    end else if(data_en_r) begin
        data_equal <= (data1 != data2);
    end
    else begin
        data_equal <= 0;
    end
end
endmodule