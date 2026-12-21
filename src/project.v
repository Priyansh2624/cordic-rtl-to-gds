`default_nettype none
module tt_um_Priyansh2624_cordic (
    input wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input wire [7:0] uio_in,
    output wire [7:0] uio_out, uio_oe,
    input wire ena, clk, rst_n
);
    wire busy, done, valid;
    wire [7:0] first;
    wire [8:0] second;
    wire _unused = &{1'b0,uio_in[7:4]};
    assign uio_oe = 8'hf0;
    assign uio_out = {second[8],valid,done,busy,4'b0};
    assign uo_out = uio_in[3] ? second[7:0] : first;
    cordic_core core (
        .clk(clk), .rst_n(rst_n), .ena(ena), .data(ui_in),
        .start(uio_in[0]), .mode(uio_in[1]), .angle_hi(uio_in[2]),
        .busy(busy), .done(done), .valid(valid),
        .first(first), .second(second)
    );
endmodule
