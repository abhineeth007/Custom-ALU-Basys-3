module alu_basys3_top (
    input  wire       clk,
    input  wire       btnU,
    input  wire       btnL,
    input  wire       btnC,
    input  wire       btnR,
    input  wire [15:0] sw,
    output wire [15:0] led,
    output wire [6:0] seg,
    output wire       dp,
    output wire [3:0] an
);

    reg  [7:0] operand_a;
    reg  [7:0] operand_b;
    reg  [3:0] latched_op;
    reg  [7:0] result_reg;
    reg        zero_reg;
    reg        carry_reg;
    reg        negative_reg;
    reg        overflow_reg;
    reg        div_zero_reg;
    reg        exception_reg;

    wire rst_pulse;
    wire load_a_pulse;
    wire exec_pulse;
    wire load_b_pulse;

    wire [7:0] alu_result;
    wire       alu_zero;
    wire       alu_carry_out;
    wire       alu_negative;
    wire       alu_overflow;
    wire       alu_div_by_zero;
    wire       alu_exception;

    wire [3:0] display_flag_nibble;

    debounce_onepulse #(.COUNTER_MAX(100000)) rst_db (
        .clk(clk),
        .rst(1'b0),
        .noisy_in(btnU),
        .pulse_out(rst_pulse)
    );

    debounce_onepulse #(.COUNTER_MAX(100000)) load_a_db (
        .clk(clk),
        .rst(rst_pulse),
        .noisy_in(btnL),
        .pulse_out(load_a_pulse)
    );

    debounce_onepulse #(.COUNTER_MAX(100000)) exec_db (
        .clk(clk),
        .rst(rst_pulse),
        .noisy_in(btnC),
        .pulse_out(exec_pulse)
    );

    debounce_onepulse #(.COUNTER_MAX(100000)) load_b_db (
        .clk(clk),
        .rst(rst_pulse),
        .noisy_in(btnR),
        .pulse_out(load_b_pulse)
    );

    alu_core #(.WIDTH(8)) dut (
        .a(operand_a),
        .b(operand_b),
        .op(latched_op),
        .result(alu_result),
        .zero(alu_zero),
        .carry_out(alu_carry_out),
        .negative(alu_negative),
        .overflow(alu_overflow),
        .div_by_zero(alu_div_by_zero),
        .exception(alu_exception)
    );

    always @(posedge clk) begin
        if (rst_pulse) begin
            operand_a     <= 8'h00;
            operand_b     <= 8'h00;
            latched_op    <= 4'h0;
            result_reg    <= 8'h00;
            zero_reg      <= 1'b1;
            carry_reg     <= 1'b0;
            negative_reg  <= 1'b0;
            overflow_reg  <= 1'b0;
            div_zero_reg  <= 1'b0;
            exception_reg <= 1'b0;
        end else begin
            if (load_a_pulse) begin
                operand_a <= sw[7:0];
            end

            if (load_b_pulse) begin
                operand_b <= sw[7:0];
            end

            if (exec_pulse) begin
                latched_op    <= sw[12:9];
                result_reg    <= alu_result;
                zero_reg      <= alu_zero;
                carry_reg     <= alu_carry_out;
                negative_reg  <= alu_negative;
                overflow_reg  <= alu_overflow;
                div_zero_reg  <= alu_div_by_zero;
                exception_reg <= alu_exception;
            end
        end
    end

    assign display_flag_nibble = {exception_reg, div_zero_reg, overflow_reg, zero_reg};

    sevenseg_mux display_unit (
        .clk(clk),
        .rst(rst_pulse),
        .hex3(latched_op),
        .hex2(display_flag_nibble),
        .hex1(result_reg[7:4]),
        .hex0(result_reg[3:0]),
        .seg(seg),
        .dp(dp),
        .an(an)
    );

    assign led[7:0]   = result_reg;
    assign led[8]     = zero_reg;
    assign led[9]     = carry_reg;
    assign led[10]    = negative_reg;
    assign led[11]    = overflow_reg;
    assign led[12]    = div_zero_reg;
    assign led[13]    = exception_reg;
    assign led[14]    = load_a_pulse;
    assign led[15]    = load_b_pulse;

endmodule
