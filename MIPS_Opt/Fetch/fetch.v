`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/29/2026 10:24:44 AM
// Design Name: 
// Module Name: fetch
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module fetch(
                input clk,
                input rst,
                input ex_mem_pc_src,
                input stall,
                input [31:0] ex_mem_npc,
                output [31:0] if_id_instr,
                output [31:0] if_id_npc
                );
        
        //internal
        wire [31:0] pc_out,
        pc_plus1,
        pc_mux,
        instr_data;
    
        mux_fetch MUX_FETCH( 
            .in_0(pc_plus1),
            .in_1(ex_mem_npc),
            .out(pc_mux),
            .sel(ex_mem_pc_src)
        );
        
        pc_fetch PC_FETCH( 
            .clk(clk),
            .reset(rst),
            .enable(!stall),
            .pc_in(pc_mux),
            .pc_out(pc_out)
        );
        
        adder_fetch ADDER_FETCH( 
            //.clk(clk),
            .rst(rst),
            .pcin(pc_out),
            .pcout(pc_plus1)
        );
        
        instr_mem_fetch INSTR_MEM_FETCH( 
            .clk(clk),
            .reset(rst),
            .addr(pc_out),
            .data(instr_data)
        );
        
        if_id IF_ID( 
            .clk(clk),
            .reset(rst),
            .enable(!stall),
            .adder_in(pc_plus1),
            .instr_in(instr_data),
            .adder_out(if_id_npc),
            .instr_out(if_id_instr)
        );
      
endmodule
