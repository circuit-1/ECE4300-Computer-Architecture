`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 11:32:11 AM
// Design Name: 
// Module Name: adder_fetch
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


module adder_fetch(

            //input clk, 
            input rst,
            input [31:0] pcin,
            output [31:0] pcout
            );
           
       /* always @(posedge clk or negedge rst) 
            begin 
                if (rst) 
                    pcout <= 32'h0; 
                else 
                    pcout <= pcin + 32'h1; 
            end
          */      
        assign pcout = rst ? 32'h0 : (pcin + 32'h1); 
endmodule
