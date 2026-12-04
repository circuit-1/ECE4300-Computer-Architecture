`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 12:06:03 PM
// Design Name: 
// Module Name: instr_mem_fetch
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


module instr_mem_fetch(
            input clk,
            input reset,
            input [31:0] addr,
            output reg [31:0] data
            );
        
        reg [31:0] instr_in [0:31];
        
        initial 
            begin 
                $readmemb("instr_mem.txt", instr_in);
            end
       
       
       /* 
        initial begin
            if(reset) begin
                data <= 32'd0;
            end else begin 
                instr_in[0] = 32'hA00000AA;
                instr_in[1] = 32'h10000011;
                instr_in[2] = 32'h20000022;
                instr_in[3] = 32'h30000033;
                instr_in[4] = 32'h40000044;
                instr_in[5] = 32'h50000055;
                instr_in[6] = 32'h60000066;
                instr_in[7] = 32'h70000077;
                instr_in[8] = 32'h80000088;
                instr_in[9] = 32'h90000099;
            end
        end             
        */ 
        integer i; 
        always @(posedge clk or negedge reset) begin
                if (reset) 
                    data <= 32'd0;
                else if (addr > 32'd23) 
                    data <= 32'h80000000; 
                else
                    data <= instr_in[addr]; // 2^32          
            end
        
endmodule
