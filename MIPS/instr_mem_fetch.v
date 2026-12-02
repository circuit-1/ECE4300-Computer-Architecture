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
       
      
        always @(*) begin
            if (reset) 
                    data <= 32'd0;
            else if (addr > 32'd23) // instr_mem.txt only contains 24 data
                    data <= 32'h80000000; // NOP
            else                    
                    data <= instr_in[addr[31:0]]; // 2^32          
        end
        
endmodule
