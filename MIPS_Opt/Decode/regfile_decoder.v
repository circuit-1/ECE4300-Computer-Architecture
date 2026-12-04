`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 10:22:53 AM
// Design Name: 
// Module Name: regfile_decoder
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


module regfile_decoder(
              input clk,
              input rst,
              input regwrite,
              input [4:0] rs, // read_data1
              input [4:0] rt, // read_data2
              input [4:0] rd, // write_reg 
              input [31:0] writedata,
              output reg [31:0] A_readdat1 = 32'h0,
              output reg [31:0] B_readdat2 = 32'h0
            );
            
          reg [31:0] gpr [0:31]; // create a gpr array has a depth of 32 and 32-bit of each depth
                                // each register (rs, rd, rt) contains 32 bits -> depth is 32-bit
          integer i; 

          initial begin
              for (i = 0; i < 32; i = i + 1)
                  gpr[i] = 32'd0;
          end
          
          always @(posedge clk) 
            begin
                if (rst) //resets all registers to 0 when reset triggered
                    begin 
                      for (i = 0; i < 32; i = i + 1)
                          gpr[i] <= 32'b0;
                    end 
                else begin
                    gpr[0] <= 32'd0;
                    if (regwrite && rd != 5'd0) // never write to $zero
                    begin 
                          gpr[rd] <= writedata; // write data value inside the location of gpr[rd]
                    end
                end
            end

            always @(*) 
                begin
                  if ((^rs) === 1'bx || rs == 5'd0)
                      A_readdat1 = 32'd0;
                  else
                      A_readdat1 = gpr[rs];

                  if ((^rt) === 1'bx || rt == 5'd0)
                      B_readdat2 = 32'd0;
                  else
                      B_readdat2 = gpr[rt];
                end
      // reg module is output the location from the input      
      
endmodule
