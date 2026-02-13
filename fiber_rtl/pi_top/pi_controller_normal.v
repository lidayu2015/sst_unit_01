
//=========================================================
// 模块：pi_controller_100M_10k_q15_16bit
// 功能：FPGA 增量式 PI 控制器
// 时钟：100MHz
// 采样率：10kHz（整数分频，无误差）
// 数据位宽：16bit，定点 Q15（1符号+0整数+15小数）
// 乘法器：调用Quartus专用altera_lpm_mult IP核
// 带积分限幅抗饱和、输出限幅、同步时序、溢出防护
// 适配Quartus，可直接综合，占用资源更少、时序更优
//=========================================================
module pi_controller_normal
#(
    parameter DATA_W    = 16,        // 16位数据位宽
    parameter Q_FMT     = 15         // Q15 定点格式（小数位15位）
)
(
    input                   clk,            // 100MHz 系统时钟
    input                   rst_n,          // 低电平同步复位

    input  signed [DATA_W-1:0] ref_i,         // 给定值 Q15（16位有符号）
    input  signed [DATA_W-1:0] fb,          // 反馈值 Q15（16位有符号）

    input  signed [DATA_W-1:0] kp,          // 比例系数 Q15（16位有符号）
    input  signed [DATA_W-1:0] ki,          // 积分系数 Q15（16位有符号）

    input  signed [DATA_W-1:0] out_min,     // 输出下限 Q15（16位有符号）
    input  signed [DATA_W-1:0] out_max,     // 输出上限 Q15（16位有符号）

    output reg signed [DATA_W-1:0] u_out    // PI 控制输出 Q15（16位有符号）
);

// 调用Quartus专用乘法器IP核（altera_lpm_mult），实现16bit×16bit有符号乘法
// 两个乘法器分别用于 kp*e_diff 和 ki*e_k，适配Q15格式，输出32位Q30结果
wire signed [2*DATA_W-1:0] kp_mult;  // kp*e_diff 结果（Q30）
wire signed [2*DATA_W-1:0] ki_mult;  // ki*e_k 结果（Q30）



//---------------------------------------------------------
// 100MHz → 10kHz 采样使能生成（核心）
//---------------------------------------------------------
localparam CNT_MAX = 14'd9999;
reg [13:0] cnt;
reg        ts_en;         // 10kHz 采样使能，单时钟脉冲

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        cnt  <= 14'd0;
        ts_en <= 1'b0;
    end else begin
        if(cnt == CNT_MAX) begin
            cnt  <= 14'd0;
            ts_en <= 1'b1;
        end else begin
            cnt  <= cnt + 14'd1;
            ts_en <= 1'b0;
        end
    end
end

//---------------------------------------------------------
// 误差计算：e(k) = ref_i - fb（16位Q15，同步更新）
//---------------------------------------------------------
reg signed [DATA_W-1:0] e_k;
reg signed [DATA_W-1:0] e_k_1;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        e_k   <= {DATA_W{1'b0}};
        e_k_1 <= {DATA_W{1'b0}};
    end else if(ts_en) begin
        e_k   <= ref_i - fb;       // 16位减法，Q15格式，输入需控制在[-1,1)内
        e_k_1 <= e_k;              // 寄存上一时刻误差
    end
end

//wire signed [DATA_W-1:0] e_diff = e_k - e_k_1;  // 误差增量（Q15格式）
wire signed [DATA_W-1:0] e_diff = e_k ;  // 误差（Q15格式）
//---------------------------------------------------------
// 增量计算：Δu = kp*(e_k) + ki*e_k（32位累加，Q30格式）
//---------------------------------------------------------
reg signed [2*DATA_W-1:0] delta_u;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)
        delta_u <= {2*DATA_W{1'b0}};
    else if(ts_en)
        delta_u <= kp_mult + ki_mult;  // 32位累加，保持Q30格式，避免溢出
end

//---------------------------------------------------------
// 上一时刻输出 u(k-1) 寄存（Q15格式）
//---------------------------------------------------------
reg signed [DATA_W-1:0] u_k_1;

//---------------------------------------------------------
// 计算未限幅输出 u(k) = u(k-1) + Δu
// 16位Q15符号扩展至32位（Q30格式）后累加，再截位回16位Q15格式
//---------------------------------------------------------
wire signed [2*DATA_W-1:0] u_k_ext  = {{DATA_W{u_k_1[DATA_W-1]}}, u_k_1};  // Q15→Q30符号扩展
wire signed [2*DATA_W-1:0] u_k_temp = u_k_ext + delta_u;                   // 32位累加（Q30格式）
reg signed [DATA_W-1:0] u_k;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)
        u_k <= {DATA_W{1'b0}};
    else if(ts_en)
        // 截位：32位Q30 → 16位Q15，取[30:15]位（对齐小数位，减少量化误差）
        u_k <= u_k_temp[DATA_W + Q_FMT - 1 : Q_FMT];
end

//---------------------------------------------------------
// 输出限幅 + 积分抗饱和（16位Q15适配，核心工程化处理）
// 限幅值需控制在Q15格式范围[-1, 0.999969482421875]内
//---------------------------------------------------------
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        u_out <= {DATA_W{1'b0}};
        u_k_1 <= {DATA_W{1'b0}};
    end else if(ts_en) begin
        if(u_k > out_max) begin
            u_out <= out_max;
            u_k_1 <= out_max;       // 抗饱和：停止积分累积
        end else if(u_k < out_min) begin
            u_out <= out_min;
            u_k_1 <= out_min;       // 抗饱和：停止积分累积
        end else begin
            u_out <= u_k;
            u_k_1 <= u_k;
        end
    end
end
// 乘法器1：计算 kp * e_diff（16bit有符号×16bit有符号，输出32bit有符号）
lpm_mult_inst kp_mult_inst (
    .clock(clk),                  // 时钟信号，与系统时钟同步
    .dataa(kp),                   // 乘数A：比例系数kp（16位Q15）
    .datab(e_diff),               // 乘数B：误差增量e_diff（16位Q15）
    .result(kp_mult),             // 乘法结果（32位Q30）
    .aclr(!rst_n),                // 异步清零，高电平有效（与rst_n反向）
    .clken(ts_en)                   // 使能信号，采样使能有效时启动乘法
);
// defparam kp_mult_inst.lpm_widtha = DATA_W;    // 乘数A位宽
// defparam kp_mult_inst.lpm_widthb = DATA_W;    // 乘数B位宽
// defparam kp_mult_inst.lpm_widthp = 2*DATA_W;  // 结果位宽
// defparam kp_mult_inst.lpm_representation = "SIGNED";  // 有符号乘法
// defparam kp_mult_inst.lpm_pipeline = 1;       // 1级流水线，平衡时序与资源

// 乘法器2：计算 ki * e_k（16bit有符号×16bit有符号，输出32bit有符号）
lpm_mult_inst ki_mult_inst (
    .clock(clk),                  // 时钟信号，与系统时钟同步
    .dataa(ki),                   // 乘数A：积分系数ki（16位Q15）
    .datab(e_k),                  // 乘数B：当前误差e_k（16位Q15）
    .result(ki_mult),             // 乘法结果（32位Q30）
    .aclr(!rst_n),                // 异步清零，高电平有效（与rst_n反向）
    .clken(ts_en)                   // 使能信号，采样使能有效时启动乘法
);
// defparam ki_mult_inst.lpm_widtha = DATA_W;    // 乘数A位宽
// defparam ki_mult_inst.lpm_widthb = DATA_W;    // 乘数B位宽
// defparam ki_mult_inst.lpm_widthp = 2*DATA_W;  // 结果位宽
// defparam ki_mult_inst.lpm_representation = "SIGNED";  // 有符号乘法
// defparam ki_mult_inst.lpm_pipeline = 1;       // 1级流水线，平衡时序与资源
endmodule