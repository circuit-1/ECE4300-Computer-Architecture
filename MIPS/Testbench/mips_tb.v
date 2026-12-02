`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/01/2026 02:20:00 AM
// Design Name: 
// Module Name: mips_tb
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


module mips_tb();

        reg clk_mips_tb = 1, rst_mips_tb; 

        mips MIPS_TB(
                .clk_mips(clk_mips_tb), 
                .rst_mips(rst_mips_tb)   
            );
      
        always 
            #5 clk_mips_tb = ~clk_mips_tb;      
      
        initial
            begin 
                rst_mips_tb = 1; 
             #50
                rst_mips_tb = 0; 
             #1000
                $finish;
            end 
            
            
endmodule
