import os

def generate_verilog_state_machine(txt_file_path, output_file_path="generated_state_machine.v"):
    """
    从txt文件解析状态机定义，并生成可综合的Verilog状态机代码
    
    Args:
        txt_file_path: 状态机描述txt文件路径
        output_file_path: 生成的Verilog代码保存路径
    """
    # 初始化解析结果
    state_machine_data = {
        "name": "StateMachine",
        "states": [],
        "transitions": [],
        "initial_state": ""
    }

    # 解析txt文件
    try:
        with open(txt_file_path, 'r', encoding='utf-8') as f:
            lines = [line.strip() for line in f if line.strip() and not line.startswith('#')]
        
        # 解析状态机名称
        for i, line in enumerate(lines):
            if line.startswith("状态机名称:"):
                state_machine_data["name"] = line.split(":", 1)[1].strip()
                lines.pop(i)
                break
        
        # 解析状态列表和转换规则
        parsing_states = False
        parsing_transitions = False
        for line in lines:
            if line == "状态列表:":
                parsing_states = True
                parsing_transitions = False
                continue
            elif line == "转换规则:":
                parsing_transitions = True
                parsing_states = False
                continue
            
            if parsing_states:
                state = line.strip()
                state_machine_data["states"].append(state)
                if not state_machine_data["initial_state"]:
                    state_machine_data["initial_state"] = state
            
            if parsing_transitions:
                parts = line.split(",")
                if len(parts) == 4:
                    state_machine_data["transitions"].append({
                        "current": parts[0].strip(),
                        "event": parts[1].strip(),
                        "target": parts[2].strip(),
                        "action": parts[3].strip()
                    })
    
    except FileNotFoundError:
        print(f"错误：找不到文件 {txt_file_path}")
        return
    except Exception as e:
        print(f"解析文件时出错：{e}")
        return

    # 生成Verilog代码模板
    # 1. 生成状态枚举定义
    state_enums = []
    for i, state in enumerate(state_machine_data["states"]):
        state_enums.append(f"    {state} = {i}")
    state_enum_str = ",\\\n".join(state_enums)

    # 2. 生成输入事件声明
    events = set([t["event"] for t in state_machine_data["transitions"]])
    input_ports = []
    for event in events:
        input_ports.append(f"input  wire        {event},")  # 事件作为电平触发信号

    # 3. 生成输出动作声明
    actions = set([t["action"] for t in state_machine_data["transitions"]])
    output_ports = []
    for action in actions:
        output_ports.append(f"output reg         {action},")  # 动作作为寄存器输出

    # 4. 生成状态转换逻辑
    next_state_logic = []
    next_state_logic.append("    case (current_state)")
    for state in state_machine_data["states"]:
        # 找到当前状态的所有转换规则
        state_trans = [t for t in state_machine_data["transitions"] if t["current"] == state]
        if state_trans:
            next_state_logic.append(f"        {state}: begin")
            # 优先级：按TXT中顺序，先匹配的事件优先
            for i, trans in enumerate(state_trans):
                cond = trans["event"]
                target = trans["target"]
                if i == 0:
                    next_state_logic.append(f"            if ({cond}) begin")
                else:
                    next_state_logic.append(f"            else if ({cond}) begin")
                next_state_logic.append(f"                next_state = {target};")
                next_state_logic.append(f"            end")
            # 默认保持当前状态
            next_state_logic.append(f"            else begin")
            next_state_logic.append(f"                next_state = {state};")
            next_state_logic.append(f"            end")
            next_state_logic.append(f"        end")
        else:
            # 无转换规则，保持当前状态
            next_state_logic.append(f"        {state}: next_state = {state};")
    next_state_logic.append("        default: next_state = " + state_machine_data["initial_state"] + ";")
    next_state_logic.append("    endcase")

    # 5. 生成动作输出逻辑
    action_logic = []
    action_logic.append("    case (current_state)")
    # 为每个状态初始化所有动作为0
    action_logic.append(f"        default: begin")
    for action in actions:
        action_logic.append(f"            {action} = 1'b0;")
    action_logic.append(f"        end")
    # 为每个转换规则设置对应的动作
    for trans in state_machine_data["transitions"]:
        action_logic.append(f"        {trans['current']}: begin")
        action_logic.append(f"            if ({trans['event']}) begin")
        action_logic.append(f"                {trans['action']} = 1'b1;")
        action_logic.append(f"            end else begin")
        action_logic.append(f"                {trans['action']} = 1'b0;")
        action_logic.append(f"            end")
        action_logic.append(f"        end")
    action_logic.append("    endcase")

    # 拼接完整Verilog代码
    verilog_template = f'''// 自动生成的状态机代码 - {state_machine_data['name']}
// 生成时间: {os.popen('date').read().strip()}
// 遵循两段式状态机设计（可综合）

module {state_machine_data['name']}(
    input  wire        clk,        // 系统时钟
    input  wire        rst_n,      // 异步复位（低有效）
    {chr(10).join(input_ports)}
    {chr(10).join(output_ports)}
    output reg [3:0]   current_state  // 当前状态输出（位宽可根据状态数调整）
);

// 状态定义
localparam {state_enum_str};

// 内部寄存器
reg [3:0] next_state;  // 下一状态

// 第一段：时序逻辑，状态寄存器
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        current_state <= {state_machine_data['initial_state']};
    end else begin
        current_state <= next_state;
    end
end

// 第二段：组合逻辑，下一状态决策
always @(*) begin
    {chr(10).join(next_state_logic)}
end

// 动作输出逻辑（组合逻辑）
always @(*) begin
    {chr(10).join(action_logic)}
end

endmodule

// ------------------- 测试平台（Testbench）示例 -------------------
`timescale 1ns/1ps
module tb_{state_machine_data['name']};

reg         clk;
reg         rst_n;
{chr(10).join([f"reg          {e};" for e in events])}
{chr(10).join([f"wire         {a};" for a in actions])}
wire [3:0]  current_state;

// 实例化被测模块
{state_machine_data['name']} u_{state_machine_data['name']}(
    .clk            (clk),
    .rst_n          (rst_n),
    {chr(10).join([f".{e}            ({e})," for e in events])}
    {chr(10).join([f".{a}            ({a})," for a in actions])}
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
    {chr(10).join([f"{e} = 1'b0;" for e in events])}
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
initial begin
    $monitor("Time = %0t | Current State = %0d | start = %b | timeout = %b | stop = %b | red = %b | green = %b | yellow = %b",
             $time, current_state, start, timeout, stop, turn_on_red_light, turn_on_green_light, turn_on_yellow_light);
    $dumpfile("waveform.vcd");
    $dumpvars(0, tb_{state_machine_data['name']});
end

endmodule
'''

    # 保存Verilog文件
    try:
        with open(output_file_path, 'w', encoding='utf-8') as f:
            f.write(verilog_template)
        print(f"Verilog状态机代码已成功生成到：{output_file_path}")
    except Exception as e:
        print(f"保存文件时出错：{e}")
        return

# 使用示例
if __name__ == "__main__":
    generate_verilog_state_machine("fsm.txt", "light_machine.v")
    