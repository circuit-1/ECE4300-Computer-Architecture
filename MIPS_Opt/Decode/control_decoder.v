`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 01:06:33 PM
// Design Name: 
// Module Name: control_decoder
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


module control_decoder(
                input clk,
                input rst,
                input [5:0] opcode,
                input [5:0] funct,
                output reg [1:0] wb,
                output reg [2:0] mem,
                output reg [3:0] ex
                );             
                
        reg [8:0] ctrl;      
       
        always @(*) begin
            ctrl = 9'b00_000_0000;
            if (!rst) begin
                case (opcode)
                    // {WB, MEM, EX}; EX = {RegDst, ALUOp1, ALUOp0, ALUSrc}
                    6'b000_000: begin
                        // An all-zero instruction is treated as a NOP.
                        if (funct == 6'b000_000)
                            ctrl = 9'b00_000_0000;
                        else
                            ctrl = 9'b10_000_1100; // R-format
                    end
                    6'b100_011: ctrl = 9'b11_010_0001; // LW
                    6'b101_011: ctrl = 9'b00_001_0001; // SW
                    6'b000_100: ctrl = 9'b00_100_0010; // BEQ
                    default:    ctrl = 9'b00_000_0000;
                endcase
            end
        end   
            
            /*
            9'b10_000_1100
            10 wb: RegWrite_MemToReg
            000 mem: Branch_MemRead_MemWrite
            1100 ex: RegDst_AluOp1_AluOp0_AluSrc
            */
        
        
         always @(*) 
            begin 
                {wb, mem, ex} = ctrl;
            end
    
endmodule
