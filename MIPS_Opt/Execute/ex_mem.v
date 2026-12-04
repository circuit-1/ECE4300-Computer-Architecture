`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/21/2026 01:36:05 PM
// Design Name: 
// Module Name: ex_mem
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


module ex_mem(
            input clk,
            input rst,
            input [1:0] ctlwb_out,
            input [2:0] ctlm_out,
            input [31:0] adder_out,
            input aluzero,
            input [31:0] aluout,
            input [31:0] readdat2,
            input [4:0] muxout,
            output reg [1:0] wb_ctlout,
            output reg [2:0] mem_ctlout,
            output reg [31:0] add_result,
            output reg  zero,
            output reg [31:0] alu_result,
            output reg [31:0] rdata2out,
            output reg [4:0] five_bit_muxout
            );

            initial begin
                wb_ctlout = 2'd0;
                mem_ctlout = 3'd0;
                add_result = 32'd0;
                zero = 1'b0;
                alu_result = 32'd0;
                rdata2out = 32'd0;
                five_bit_muxout = 5'd0;
            end
            
            always @(posedge clk) 
                begin 
                    if (rst) begin
                        wb_ctlout <= 2'd0;
                        mem_ctlout <= 3'd0;
                        add_result <= 32'd0;
                        zero <= 1'b0;
                        alu_result <= 32'd0;
                        rdata2out <= 32'd0;
                        five_bit_muxout <= 5'd0;
                    end
                    else begin
                        wb_ctlout <= ctlwb_out;
                        mem_ctlout <= ctlm_out;
                        add_result <= adder_out;
                        zero <= aluzero;
                        alu_result <= aluout;
                        rdata2out <= readdat2;
                        five_bit_muxout <= muxout;
                    end
                end
            
endmodule
