`timescale 1ns / 1ps

module tb_alu_core;

    localparam WIDTH = 8;

    reg  [WIDTH-1:0] a;
    reg  [WIDTH-1:0] b;
    reg  [3:0]       op;
    wire [WIDTH-1:0] result;
    wire             zero;
    wire             carry_out;
    wire             negative;
    wire             overflow;
    wire             div_by_zero;
    wire             exception;

    localparam [3:0] OP_ADD = 4'b0000;
    localparam [3:0] OP_SUB = 4'b0001;
    localparam [3:0] OP_MUL = 4'b0111;
    localparam [3:0] OP_DIV = 4'b1000;
    localparam [3:0] OP_MOD = 4'b1001;
    localparam [3:0] OP_SLT = 4'b1010;

    integer failures;

    alu_core #(.WIDTH(WIDTH)) dut (
        .a(a),
        .b(b),
        .op(op),
        .result(result),
        .zero(zero),
        .carry_out(carry_out),
        .negative(negative),
        .overflow(overflow),
        .div_by_zero(div_by_zero),
        .exception(exception)
    );

    task check_case;
        input [WIDTH-1:0] exp_result;
        input             exp_zero;
        input             exp_carry;
        input             exp_negative;
        input             exp_overflow;
        input             exp_div_zero;
        input             exp_exception;
        input [8*32-1:0]  label;
        begin
            #1;
            if ((result !== exp_result) ||
                (zero !== exp_zero) ||
                (carry_out !== exp_carry) ||
                (negative !== exp_negative) ||
                (overflow !== exp_overflow) ||
                (div_by_zero !== exp_div_zero) ||
                (exception !== exp_exception)) begin
                failures = failures + 1;
                $display("FAIL: %0s", label);
                $display("  got result=%h zero=%b carry=%b negative=%b overflow=%b div0=%b exception=%b",
                         result, zero, carry_out, negative, overflow, div_by_zero, exception);
                $display("  exp result=%h zero=%b carry=%b negative=%b overflow=%b div0=%b exception=%b",
                         exp_result, exp_zero, exp_carry, exp_negative, exp_overflow, exp_div_zero, exp_exception);
            end else begin
                $display("PASS: %0s", label);
            end
        end
    endtask

    initial begin
        failures = 0;

        a = 8'd15; b = 8'd1; op = OP_ADD;
        check_case(8'h10, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, "add normal");

        a = 8'h7f; b = 8'h01; op = OP_ADD;
        check_case(8'h80, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, "add signed overflow");

        a = 8'h00; b = 8'h01; op = OP_SUB;
        check_case(8'hff, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, "subtract negative result");

        a = 8'h80; b = 8'h01; op = OP_SUB;
        check_case(8'h7f, 1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 1'b1, "subtract signed overflow");

        a = 8'd10; b = 8'd11; op = OP_MUL;
        check_case(8'h6e, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, "multiply in range");

        a = 8'd50; b = 8'd6; op = OP_MUL;
        check_case(8'h00, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, "multiply overflow");

        a = -8'sd24; b = 8'sd6; op = OP_DIV;
        check_case(8'hfc, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, "signed divide");

        a = 8'd25; b = 8'd0; op = OP_DIV;
        check_case(8'h00, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b1, "divide by zero");

        a = 8'h80; b = 8'hff; op = OP_DIV;
        check_case(8'h00, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, "divide overflow minint/-1");

        a = -8'sd25; b = 8'sd7; op = OP_MOD;
        check_case(8'hfc, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, "signed modulus");

        a = -8'sd5; b = 8'sd2; op = OP_SLT;
        check_case(8'h01, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, "set less than signed");

        if (failures == 0) begin
            $display("All ALU tests passed.");
        end else begin
            $display("ALU tests failed: %0d case(s).", failures);
        end

        $finish;
    end

endmodule
