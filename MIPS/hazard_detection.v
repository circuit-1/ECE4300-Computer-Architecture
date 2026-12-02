`timescale 1ns / 1ps

module hazard_detection(
    input wire [5:0] if_id_opcode,
    input wire [4:0] if_id_rs,
    input wire [4:0] if_id_rt,
    input wire id_ex_memread,
    input wire [4:0] id_ex_rt,
    output wire stall
);
    wire uses_rs = (if_id_opcode == 6'b000000) ||
                   (if_id_opcode == 6'b100011) ||
                   (if_id_opcode == 6'b101011) ||
                   (if_id_opcode == 6'b000100);
    wire uses_rt = (if_id_opcode == 6'b000000) ||
                   (if_id_opcode == 6'b101011) ||
                   (if_id_opcode == 6'b000100);

    assign stall = id_ex_memread &&
                   (id_ex_rt != 5'd0) &&
                   ((uses_rs && (id_ex_rt == if_id_rs)) ||
                    (uses_rt && (id_ex_rt == if_id_rt)));
endmodule
