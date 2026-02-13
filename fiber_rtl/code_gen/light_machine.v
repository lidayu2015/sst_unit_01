// 自动生成的状态机代码 - LightMachine
// 生成时间: 当前日期: 2026/02/11 周三 
//输入新日期: (年月日)
// 遵循两段式状态机设计（可综合）

module LightMachine(
    input  wire        clk,        // 系统时钟
    input  wire        rst_n,      // 异步复位（低有效）
    input  wire        timeout,
input  wire        start,
input  wire        stop,
    output reg         turn_off_all_lights,
output reg         turn_on_red_light,
output reg         turn_on_yellow_light,
output reg         turn_on_green_light,
    output reg [3:0]   current_state  // 当前状态输出（位宽可根据状态数调整）
);

// 状态定义
localparam     Idle = 0,\
    Red = 1,\
    Green = 2,\
    Yellow = 3;

// 内部寄存器
reg [3:0] next_state;  // 下一状态

// 第一段：时序逻辑，状态寄存器
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        current_state <= Idle;
    end else begin
        current_state <= next_state;
    end
end

// 第二段：组合逻辑，下一状态决策
always @(*) begin
        case (current_state)
        Idle: begin
            if (start) begin
                next_state = Red;
            end
            else begin
                next_state = Idle;
            end
        end
        Red: begin
            if (timeout) begin
                next_state = Green;
            end
            else if (stop) begin
                next_state = Idle;
            end
            else begin
                next_state = Red;
            end
        end
        Green: begin
            if (timeout) begin
                next_state = Yellow;
            end
            else begin
                next_state = Green;
            end
        end
        Yellow: begin
            if (timeout) begin
                next_state = Red;
            end
            else begin
                next_state = Yellow;
            end
        end
        default: next_state = Idle;
    endcase
end

// 动作输出逻辑（组合逻辑）
always @(*) begin
        case (current_state)
        default: begin
            turn_off_all_lights = 1'b0;
            turn_on_red_light = 1'b0;
            turn_on_yellow_light = 1'b0;
            turn_on_green_light = 1'b0;
        end
        Idle: begin
            if (start) begin
                turn_on_red_light = 1'b1;
            end else begin
                turn_on_red_light = 1'b0;
            end
        end
        Red: begin
            if (timeout) begin
                turn_on_green_light = 1'b1;
            end else begin
                turn_on_green_light = 1'b0;
            end
        end
        Green: begin
            if (timeout) begin
                turn_on_yellow_light = 1'b1;
            end else begin
                turn_on_yellow_light = 1'b0;
            end
        end
        Yellow: begin
            if (timeout) begin
                turn_on_red_light = 1'b1;
            end else begin
                turn_on_red_light = 1'b0;
            end
        end
        Red: begin
            if (stop) begin
                turn_off_all_lights = 1'b1;
            end else begin
                turn_off_all_lights = 1'b0;
            end
        end
    endcase
end

endmodule

// ------------------- 测试平台（Testbench）示例 -------------------
`timescale 1ns/1ps
module tb_LightMachine;

reg         clk;
reg         rst_n;
reg          timeout;
reg          start;
reg          stop;
wire         turn_off_all_lights;
wire         turn_on_red_light;
wire         turn_on_yellow_light;
wire         turn_on_green_light;
wire [3:0]  current_state;

// 实例化被测模块
LightMachine u_LightMachine(
    .clk            (clk),
    .rst_n          (rst_n),
    .timeout            (timeout),
.start            (start),
.stop            (stop),
    .turn_off_all_lights            (turn_off_all_lights),
.turn_on_red_light            (turn_on_red_light),
.turn_on_yellow_light            (turn_on_yellow_light),
.turn_on_green_light            (turn_on_green_light),
    .current_state  (current_state)
);

// 生成时钟
initial begin
    clk = 1'b0;
    forever #10 clk = ~clk;  // 50MHz时钟
end

// 测试流程
initial begin
    // 初始化
    rst_n = 1'b0;
    timeout = 1'b0;
start = 1'b0;
stop = 1'b0;
    #20;
    rst_n = 1'b1;
    #20;

    // 触发start事件
    start = 1'b1;
    #20;
    start = 1'b0;
    #40;

    // 触发timeout事件，模拟状态转换
    timeout = 1'b1;
    #20;
    timeout = 1'b0;
    #40;

    // 再次触发timeout
    timeout = 1'b1;
    #20;
    timeout = 1'b0;
    #40;

    // 触发stop事件
    stop = 1'b1;
    #20;
    stop = 1'b0;
    #40;

    // 结束仿真
    $finish;
end

// 波形打印
/*
initial begin
    $monitor("Time = %0t | Current State = %0d | start = %b | timeout = %b | stop = %b | red = %b | green = %b | yellow = %b",
             $time, current_state, start, timeout, stop, turn_on_red_light, turn_on_green_light, turn_on_yellow_light);
    $dumpfile("waveform.vcd");
    $dumpvars(0, tb_LightMachine);
end
    */

endmodule
