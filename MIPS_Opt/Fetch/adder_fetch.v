`timescale 1ns / 1ps

module adder_fetch(
    input wire rst,
    input wire [31:0] pcin,
    output wire [31:0] pcout
);
    assign pcout = rst ? 32'd0 : (pcin + 32'd1);
endmodule
