`timescale 1ns/1ps

module tb_pi_top;

parameter DATA_W = 16;    // 16位数据位宽
parameter Q_FMT  = 15;    // Q15 定点格式（小数位15位）
parameter TS     = 100_000;  // 采样周期100us（对应10kHz采样率）

reg         clk;
reg         rst_n;

wire signed [DATA_W-1:0] ref_i;
reg  signed [DATA_W-1:0] fb;  // 改为reg型，用于动态调整反馈值

reg  signed [DATA_W-1:0] kp;
reg  signed [DATA_W-1:0] ki;
reg  signed [DATA_W-1:0] out_min;
reg  signed [DATA_W-1:0] out_max;

wire signed [DATA_W-1:0] u_out;

// 100MHz 时钟（周期10ns）
initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
end

// 例化 PI 控制器（16位Q15，Quartus乘法器适配）
pi_controller
#(
    .DATA_W(DATA_W),
    .Q_FMT(Q_FMT)
)
pi_inst
(
    .clk(clk),
    .rst_n(rst_n),
    .ref_i(ref_i),
    .fb(fb),
    .kp(kp),
    .ki(ki),
    .out_min(out_min),
    .out_max(out_max),
    .u_out(u_out)
);

// 给定值（16位Q15格式，模拟阶跃给定）
// ref_i=0.8 → Q15值=0.8*32768=26214，符合Q15范围[-32768,32767]
assign ref_i = 16'd26214;

// 反馈调整逻辑（核心：模拟实际闭环系统，根据PI输出动态调整反馈）
// 仿真被控对象特性：反馈跟随输出变化，添加小幅延迟与阻尼，贴合实际场景
reg [15:0] fb_cnt;  // 反馈调整计数，同步采样周期
reg signed [2*DATA_W-1:0] fb_temp;  // 临时变量，避免调整时溢出（Q30格式）
reg signed [2*DATA_W-1:0] fb_temp1;  // 临时变量，避免调整时溢出（Q30格式）
reg signed [2*DATA_W-1:0] fb_temp2;  // 临时变量，避免调整时溢出（Q30格式）
reg [15:0] adjust_cnt;
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        fb      <= 16'd26213;  // 初始反馈：0.2→Q15=6554，与原初始值一致
        fb_cnt  <= 16'd0;
        fb_temp <= {2*DATA_W{1'b0}};
        fb_temp1 <= {2*DATA_W{1'b0}};
        fb_temp2 <= {2*DATA_W{1'b0}};
        adjust_cnt <= 16'd0;
    end else begin
        if(fb_cnt == TS/10 - 1) begin  // 同步采样周期（100us/10ns=10000个时钟）
            fb_cnt <= 16'd0;
            adjust_cnt <= adjust_cnt + 1;
            // 反馈调整公式：fb = fb + u_out * 系数（系数0.1→Q15=3277，避免调整过快）
            // 先扩位运算（Q15×Q15=Q30），再截位回Q15，防止溢出
                fb_temp1 <= u_out <<11;  // u_out×0.1   
                fb_temp2 <= fb <<15 ;  // 等价于fb   
                fb_temp <= fb_temp2 + fb_temp1;  // 等价于fb + u_out×0.1              
             //   fb <= fb_temp[DATA_W + Q_FMT -1  : Q_FMT];     // Q30→Q15截位，对齐小数位
            // 反馈限幅：确保反馈值落在Q15有效范围，避免异常溢出
                $display("fb:%d",fb);
            //    $display("fb_temp1:%d",fb_temp1);
           //     $display("fb_temp2:%d",fb_temp2);
           //     $display("fb_temp:%d",fb_temp);
                /*
            if(fb > 16'd32767) begin
                fb <= 16'd32767;
                $display("Feedback overflow!");
                end
            if(fb < -16'd32768) begin
                fb <= -16'd32768;
                $display("Feedback underflow!");
            end
                */
        end else begin
            fb_cnt <= fb_cnt + 16'd1;
        end
    end
end

// 系统初始化与参数配置
initial begin
    rst_n    = 1'b0;
    // Kp=0.6 → Q15值=0.6*32768=19661（16位有符号）
  //  kp       = 16'd19661;
    kp       = 16'd1; // 0.5
    // Ki=0.1 → Q15值=0.1*32768=3277（16位有符号）
  //  ki       = 16'd3277;
  //  ki       = 16'd32767; // 不能是32768会变负值
    ki       = 16'd1; // 不能是32768会变负值
    // 输出下限-0.9 → Q15值=-0.9*32768=-29491
    out_min  = -16'd29491;
    // 输出上限0.9 → Q15值=0.9*32768=29491
    out_max  = 16'd29491;

    #200;
    rst_n = 1'b1;  // 释放复位

    #5_000_000;    // 运行5ms（覆盖50个采样周期，观察闭环反馈收敛过程）
    $stop;         // 停止仿真，可观察反馈跟随输出收敛至给定值附近
end

endmodule