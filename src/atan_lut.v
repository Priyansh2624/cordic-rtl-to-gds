`default_nettype none
// atan(2^-i) in units of 1/128 degree.
module atan_lut(input wire [3:0] i, output reg signed [16:0] step);
    always @* begin
        case (i)
            0: step = 5760;
            1: step = 3400;
            2: step = 1797;
            3: step = 912;
            4: step = 458;
            5: step = 229;
            6: step = 115;
            7: step = 57;
            8: step = 29;
            9: step = 14;
            10: step = 7;
            11: step = 4;
            default: step = 0;
        endcase
    end
endmodule
