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
        integer i;
        
        initial 
            begin 
                for (i = 0; i < 32; i = i + 1)
                    instr_in[i] = 32'd0;
                $readmemb("instr_opt2.mem", instr_in);
            end
       
      
        always @(*) begin
            if (reset || addr >= 32'd32)
                data = 32'd0;
            else
                data = instr_in[addr[4:0]];
        end
        
endmodule
