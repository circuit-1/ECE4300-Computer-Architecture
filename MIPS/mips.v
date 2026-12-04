`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/29/2026 12:50:58 PM
// Design Name: 
// Module Name: mips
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


module mips(
        input clk_mips, 
        input rst_mips     
    );
    
    // fetch 
    wire[31:0] if_id_npc_mips; 
    
    // decoder
    wire [31:0] if_id_mips; 
    wire [1:0] id_ex_wb_mips;
    wire [2:0] id_ex_mem_mips; 
    wire [3:0] id_ex_ex_mips; 
    wire [31:0] id_ex_npc_mips; 
    wire [31:0] read_data1_mips, read_data2_mips, sign_ext_mips;
    wire [4:0] out_id_ex_2016_mips, out_id_ex_1511_mips;
    
    // execute 
    wire [1:0] wb_ex_mips; 
    wire [2:0] m_ex_mips; 
    wire [31:0] out_adder_ex_mips; 
    wire [31:0] out_alu_ex_mips; 
    wire [31:0] out_read_data2_ex_mips;
    wire [4:0] out_fivebitmux_ex_mips;
    wire zero_ex_mips; 
    
    // memory
    wire out_RegWrite_mem_mips, out_MemToReg_mem_mips, out_PCSrs_mem_mips; 
    wire [31:0] out_read_data_mem_mips, out_alu_mem_mips, out_WriteData_mem_mips; 
    wire [4:0] out_WriteReg_mem_mips; 
   
    fetch FETCH_MIPS (
                .clk(clk_mips),
                .rst(rst_mips),
                .ex_mem_pc_src(out_PCSrs_mem_mips),
                .ex_mem_npc(out_adder_ex_mips),
                .if_id_instr(if_id_mips),
                .if_id_npc(if_id_npc_mips)
                );
                
    decoder DECODER_MIPS(
                .clk_top(clk_mips),
                .rst_top(rst_mips),
                .if_id_latch(if_id_mips), 
                .RegWrite(out_RegWrite_mem_mips),
                .mem_wb_write_data(out_WriteData_mem_mips),    // WriteRegLocation
                .wb_write_reg_location(out_WriteReg_mem_mips), //rd
                .npc_in(if_id_npc_mips),
                
                .npc_out(id_ex_npc_mips), // starts initial value of 0
                .id_ex_wb(id_ex_wb_mips), 
                .id_ex_mem(id_ex_mem_mips), 
                .id_ex_ex(id_ex_ex_mips), 
                .id_ex_readdata1(read_data1_mips), 
                .id_ex_readdata2(read_data2_mips), 
                .id_ex_signExt(sign_ext_mips),
                .id_ex_instr_2016(out_id_ex_2016_mips), 
                .id_ex_instr_1511(out_id_ex_1511_mips)                              
            );
           
     execute EXECUTE_MIPS(
            .clk(clk_mips),
            .rst(rst_mips),
            .ctlwb_in(id_ex_wb_mips),
            .ctlm_in(id_ex_mem_mips),
            .npc(id_ex_npc_mips),
            .rdata1(read_data1_mips),
            .rdata2(read_data2_mips),
            .s_extend(sign_ext_mips),
            .instr_2016(out_id_ex_2016_mips),
            .instr_1511(out_id_ex_1511_mips),
            .alusrc(id_ex_ex_mips[0]),
            .regsdt(id_ex_ex_mips[3]),
            .alu_op(id_ex_ex_mips[2:1]),
            .ctlwb_out_latch(wb_ex_mips),
            .ctlm_out_latch(m_ex_mips),
            .adder_result_latch(out_adder_ex_mips),
            .alu_result_latch(out_alu_ex_mips),
            .rdata2_out_latch(out_read_data2_ex_mips),
            .muxout_out_latch(out_fivebitmux_ex_mips),
            .zero_latch(zero_ex_mips)
            );   
     
     
      memory MEMORY_MIPS(
            .clk_top(clk_mips),
            .rst_top(rst_mips),
            .wb_ctlout(wb_ex_mips),
            .m_ctlout(m_ex_mips[2]), 
            .zero_in(zero_ex_mips), 
            .mem_read_in(m_ex_mips[1]), 
            .mem_write_in(m_ex_mips[0]), 
            .alu_result(out_alu_ex_mips), 
            .read_data2_ex_mem(out_read_data2_ex_mips),
            .FiveBitMuxout(out_fivebitmux_ex_mips), 
            .read_data_top(out_read_data_mem_mips), 
            .mem_alu_result_top(out_alu_mem_mips), 
            .WriteData_top(out_WriteData_mem_mips),
            .RegWrite(out_RegWrite_mem_mips), 
            .MemToReg_top(out_MemToReg_mem_mips), 
            .PCSrs_out(out_PCSrs_mem_mips),
            .MemWriteReg(out_WriteReg_mem_mips)
            );     
           
                
                
endmodule
