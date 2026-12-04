`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 11:36:41 AM
// Design Name: 
// Module Name: pc_fetch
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


module pc_fetch(
            input clk,
            input reset,
            input enable,
            input [31:0] pc_in,
            output reg [31:0] pc_out
            );
            
        always @(posedge clk) 
            begin
                if(reset) 
                    pc_out <= 32'd0;                
                else if(enable)
                    pc_out <= pc_in; 
            end
               
endmodule
