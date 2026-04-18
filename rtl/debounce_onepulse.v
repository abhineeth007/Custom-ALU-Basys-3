module debounce_onepulse #(
    parameter integer COUNTER_MAX = 100000
) (
    input  wire clk,
    input  wire rst,
    input  wire noisy_in,
    output reg  pulse_out
);

    localparam integer COUNTER_W = $clog2(COUNTER_MAX);

    reg sync_ff0;
    reg sync_ff1;
    reg debounced_state;
    reg debounced_state_d;
    reg [COUNTER_W-1:0] counter;

    always @(posedge clk) begin
        if (rst) begin
            sync_ff0          <= 1'b0;
            sync_ff1          <= 1'b0;
            debounced_state   <= 1'b0;
            debounced_state_d <= 1'b0;
            counter           <= {COUNTER_W{1'b0}};
            pulse_out         <= 1'b0;
        end else begin
            sync_ff0 <= noisy_in;
            sync_ff1 <= sync_ff0;

            if (sync_ff1 == debounced_state) begin
                counter <= {COUNTER_W{1'b0}};
            end else if (counter == COUNTER_MAX - 1) begin
                counter         <= {COUNTER_W{1'b0}};
                debounced_state <= sync_ff1;
            end else begin
                counter <= counter + 1'b1;
            end

            debounced_state_d <= debounced_state;
            pulse_out         <= debounced_state & ~debounced_state_d;
        end
    end

endmodule
