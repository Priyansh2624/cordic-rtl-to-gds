`default_nettype none
module cordic_core (
    input wire clk, rst_n, ena, start, mode, angle_hi,
    input wire [7:0] data,
    output wire busy,
    output reg done, valid,
    output reg [7:0] first,
    output reg [8:0] second
);
    localparam IDLE=2'd0, LOAD=2'd1, ROTATE=2'd2, WRITE=2'd3;
    reg [1:0] state;
    reg [3:0] i;
    reg vectoring, zero_vector;
    reg [8:0] operand;
    reg signed [17:0] x, y; // eight fractional bits
    reg signed [16:0] z;    // seven fractional bits, degrees
    wire signed [16:0] step;
    atan_lut angles(.i(i), .step(step));
    assign busy = state != IDLE;
    wire signed [17:0] xs = x >>> i;
    wire signed [17:0] ys = y >>> i;
    wire positive = vectoring ? y[17] : !z[16];
    // Widen before negation so -128 is supported.
    wire signed [17:0] vx = {{2{operand[7]}},operand[7:0],8'd0};
    wire signed [17:0] vy = {{2{data[7]}},data,8'd0};
    wire signed [16:0] degrees = {1'b0,operand,7'd0};

    function [7:0] rounded;
        input signed [17:0] v;
        reg signed [17:0] r;
        begin
            r = (v + 18'sd128) >>> 8;
            if (r > 127) rounded = 8'd127;
            else if (r < -127) rounded = 8'h81;
            else rounded = r[7:0];
        end
    endfunction

    // Approximate reciprocal gain by 2487/4096 with shifts.
    wire signed [17:0] mag = (x >>> 1) + (x >>> 3) - (x >>> 6)
                           - (x >>> 9) - (x >>> 12);
    wire signed [16:0] phase_deg = (z + 17'sd64) >>> 7;
    wire signed [16:0] wrapped = phase_deg < 0 ? phase_deg + 17'sd360 :
                                phase_deg >= 360 ? phase_deg - 17'sd360 : phase_deg;

    always @(posedge clk) begin
        if (!rst_n) begin
            state <= IDLE;
            done <= 0;
            valid <= 0;
            first <= 0;
            second <= 0;
            i <= 0;
            operand <= 0;
            vectoring <= 0;
            zero_vector <= 0;
            x <= 0;
            y <= 0;
            z <= 0;
        end else begin
            done <= 0;
            if (ena) begin
                case (state)
                    IDLE: if (start) begin
                        operand <= {angle_hi,data};
                        vectoring <= mode;
                        valid <= 0;
                        state <= LOAD;
                    end
                    LOAD: begin
                        i <= 0;
                        state <= ROTATE;
                        zero_vector <= (operand[7:0] == 0 && data == 0);
                        if (vectoring) begin
                            // Rotate left-half-plane vectors by 180 degrees first.
                            x <= operand[7] ? -vx : vx;
                            y <= operand[7] ? -vy : vy;
                            z <= operand[7] ? 17'sd23040 : 0;
                        end else begin
                            y <= 0;
                            if (operand > 90 && operand <= 270) begin
                                x <= -18'sd19743;
                                z <= degrees - 17'sd23040;
                            end else begin
                                x <= 18'sd19743; // 127 * 256 / gain
                                if (operand > 360) z <= 0;
                                else if (operand > 270) z <= degrees - 17'sd46080;
                                else z <= degrees;
                            end
                        end
                    end
                    ROTATE: begin
                        x <= positive ? x - ys : x + ys;
                        y <= positive ? y + xs : y - xs;
                        z <= positive ? z - step : z + step;
                        if (i == 11) state <= WRITE;
                        else i <= i + 1'b1;
                    end
                    WRITE: begin
                        if (vectoring) begin
                            first <= zero_vector ? 8'd0 : mag[15:8] + {7'd0,mag[7]};
                            second <= zero_vector ? 9'd0 : wrapped[8:0];
                        end else begin
                            first <= rounded(y);
                            second <= {1'b0,rounded(x)};
                        end
                        valid <= 1;
                        done <= 1;
                        state <= IDLE;
                    end
                endcase
            end
        end
    end
endmodule
