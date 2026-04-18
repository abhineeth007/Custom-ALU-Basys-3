module alu_core #(
    parameter WIDTH = 8
) (
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire [3:0]       op,
    output reg  [WIDTH-1:0] result,
    output reg              zero,
    output reg              carry_out,
    output reg              negative,
    output reg              overflow,
    output reg              div_by_zero,
    output reg              exception
);

    localparam [3:0] OP_ADD  = 4'b0000;
    localparam [3:0] OP_SUB  = 4'b0001;
    localparam [3:0] OP_AND  = 4'b0010;
    localparam [3:0] OP_OR   = 4'b0011;
    localparam [3:0] OP_XOR  = 4'b0100;
    localparam [3:0] OP_SLL  = 4'b0101;
    localparam [3:0] OP_SRL  = 4'b0110;
    localparam [3:0] OP_MUL  = 4'b0111;
    localparam [3:0] OP_DIV  = 4'b1000;
    localparam [3:0] OP_MOD  = 4'b1001;
    localparam [3:0] OP_SLT  = 4'b1010;
    localparam [3:0] OP_PASS = 4'b1011;

    reg [WIDTH:0] add_ext;
    reg [WIDTH:0] sub_ext;
    reg signed [WIDTH-1:0] a_signed;
    reg signed [WIDTH-1:0] b_signed;
    reg signed [(2*WIDTH)-1:0] mul_signed;
    reg signed [WIDTH-1:0] div_q_signed;
    reg signed [WIDTH-1:0] mod_r_signed;
    reg [WIDTH-1:0] shift_amt;
    reg signed [WIDTH-1:0] min_signed_value;
    reg signed [WIDTH-1:0] minus_one_value;

    always @(*) begin
        add_ext          = {1'b0, a} + {1'b0, b};
        sub_ext          = {1'b0, a} - {1'b0, b};
        a_signed         = a;
        b_signed         = b;
        mul_signed       = a_signed * b_signed;
        div_q_signed     = {WIDTH{1'b0}};
        mod_r_signed     = {WIDTH{1'b0}};
        shift_amt        = b[($clog2(WIDTH)-1):0];
        min_signed_value = {1'b1, {(WIDTH-1){1'b0}}};
        minus_one_value  = {WIDTH{1'b1}};

        result      = {WIDTH{1'b0}};
        zero        = 1'b0;
        carry_out   = 1'b0;
        negative    = 1'b0;
        overflow    = 1'b0;
        div_by_zero = 1'b0;
        exception   = 1'b0;

        case (op)
            OP_ADD: begin
                result    = add_ext[WIDTH-1:0];
                carry_out = add_ext[WIDTH];
                overflow  = (~(a[WIDTH-1] ^ b[WIDTH-1])) & (a[WIDTH-1] ^ result[WIDTH-1]);
            end

            OP_SUB: begin
                result    = sub_ext[WIDTH-1:0];
                carry_out = ~sub_ext[WIDTH];
                overflow  = (a[WIDTH-1] ^ b[WIDTH-1]) & (a[WIDTH-1] ^ result[WIDTH-1]);
            end

            OP_AND: begin
                result = a & b;
            end

            OP_OR: begin
                result = a | b;
            end

            OP_XOR: begin
                result = a ^ b;
            end

            OP_SLL: begin
                result = a << shift_amt;
            end

            OP_SRL: begin
                result = a >> shift_amt;
            end

            OP_MUL: begin
                result   = mul_signed[WIDTH-1:0];
                overflow = (mul_signed[(2*WIDTH)-1:WIDTH] != {WIDTH{mul_signed[WIDTH-1]}});
                if (overflow) begin
                    result    = {WIDTH{1'b0}};
                    exception = 1'b1;
                end
            end

            OP_DIV: begin
                if (b == {WIDTH{1'b0}}) begin
                    result      = {WIDTH{1'b0}};
                    div_by_zero = 1'b1;
                    exception   = 1'b1;
                end else if ((a_signed == min_signed_value) && (b_signed == minus_one_value)) begin
                    result    = {WIDTH{1'b0}};
                    overflow  = 1'b1;
                    exception = 1'b1;
                end else begin
                    div_q_signed = a_signed / b_signed;
                    result       = div_q_signed[WIDTH-1:0];
                end
            end

            OP_MOD: begin
                if (b == {WIDTH{1'b0}}) begin
                    result      = {WIDTH{1'b0}};
                    div_by_zero = 1'b1;
                    exception   = 1'b1;
                end else if ((a_signed == min_signed_value) && (b_signed == minus_one_value)) begin
                    result    = {WIDTH{1'b0}};
                    overflow  = 1'b1;
                    exception = 1'b1;
                end else begin
                    mod_r_signed = a_signed % b_signed;
                    result       = mod_r_signed[WIDTH-1:0];
                end
            end

            OP_SLT: begin
                result = {{(WIDTH-1){1'b0}}, (a_signed < b_signed)};
            end

            OP_PASS: begin
                result = a;
            end

            default: begin
                result = {WIDTH{1'b0}};
            end
        endcase

        if ((op == OP_ADD) || (op == OP_SUB)) begin
            exception = overflow;
        end

        zero     = (result == {WIDTH{1'b0}});
        negative = result[WIDTH-1] & ~exception;
    end

endmodule
