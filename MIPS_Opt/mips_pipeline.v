`timescale 1ns / 1ps

module mips_pipeline(
    input wire clk_mips,
    input wire rst_mips
);
    wire [31:0] if_id_mips, if_id_npc_mips;
    wire [31:0] id_ex_npc_mips, read_data1_mips, read_data2_mips, sign_ext_mips;
    wire [1:0] id_ex_wb_mips;
    wire [2:0] id_ex_mem_mips;
    wire [3:0] id_ex_ex_mips;
    wire [4:0] id_ex_rs_mips, out_id_ex_2016_mips, out_id_ex_1511_mips;

    wire [1:0] wb_ex_mips;
    wire [2:0] m_ex_mips;
    wire [31:0] out_adder_ex_mips, out_alu_ex_mips, out_read_data2_ex_mips;
    wire [4:0] out_fivebitmux_ex_mips;
    wire zero_ex_mips;

    wire [31:0] out_read_data_mem_mips, out_alu_mem_mips, out_WriteData_mem_mips;
    wire [4:0] out_WriteReg_mem_mips;
    wire out_RegWrite_mem_mips, out_MemToReg_mem_mips;
    wire out_PCSrs_mem_mips, stall_mips;
    wire [1:0] forward_a_mips, forward_b_mips;
    wire [31:0] forwarded_rdata1_mips, forwarded_rdata2_mips;

    hazard_detection HAZARD_DETECTION (
        .if_id_opcode(if_id_mips[31:26]),
        .if_id_rs(if_id_mips[25:21]),
        .if_id_rt(if_id_mips[20:16]),
        .id_ex_memread(id_ex_mem_mips[1]),
        .id_ex_rt(out_id_ex_2016_mips),
        .stall(stall_mips)
    );

    forwarding_unit_execute FORWARDING_UNIT (
        .id_ex_rs(id_ex_rs_mips),
        .id_ex_rt(out_id_ex_2016_mips),
        .ex_mem_dest(out_fivebitmux_ex_mips),
        .mem_wb_dest(out_WriteReg_mem_mips),
        .ex_mem_regwrite(wb_ex_mips[1]),
        .ex_mem_memtoreg(wb_ex_mips[0]),
        .mem_wb_regwrite(out_RegWrite_mem_mips),
        .forward_a(forward_a_mips),
        .forward_b(forward_b_mips)
    );

    assign forwarded_rdata1_mips =
        rst_mips ? 32'd0 :
        (forward_a_mips == 2'b10) ? out_alu_ex_mips :
        (forward_a_mips == 2'b01) ? out_WriteData_mem_mips : read_data1_mips;

    assign forwarded_rdata2_mips =
        rst_mips ? 32'd0 :
        (forward_b_mips == 2'b10) ? out_alu_ex_mips :
        (forward_b_mips == 2'b01) ? out_WriteData_mem_mips : read_data2_mips;

    fetch FETCH_MIPS_OPT (
        .clk(clk_mips), .rst(rst_mips), .stall(stall_mips),
        .ex_mem_pc_src(out_PCSrs_mem_mips), .ex_mem_npc(out_adder_ex_mips),
        .if_id_instr(if_id_mips), .if_id_npc(if_id_npc_mips)
    );

    decoder DECODER_MIPS_OPT (
        .clk_top(clk_mips), .rst_top(rst_mips), .stall(stall_mips),
        .if_id_latch(if_id_mips),
        .RegWrite(out_RegWrite_mem_mips),
        .mem_wb_write_data(out_WriteData_mem_mips),
        .wb_write_reg_location(out_WriteReg_mem_mips),
        .npc_in(if_id_npc_mips), .npc_out(id_ex_npc_mips),
        .id_ex_wb(id_ex_wb_mips), .id_ex_mem(id_ex_mem_mips), .id_ex_ex(id_ex_ex_mips),
        .id_ex_readdata1(read_data1_mips),
        .id_ex_readdata2(read_data2_mips),
        .id_ex_signExt(sign_ext_mips),
        .id_ex_instr_2521(id_ex_rs_mips),
        .id_ex_instr_2016(out_id_ex_2016_mips),
        .id_ex_instr_1511(out_id_ex_1511_mips)
    );

    // EX control format: {RegDst, ALUOp1, ALUOp0, ALUSrc}.
    execute EXECUTE_MIPS_OPT (
        .clk(clk_mips), .rst(rst_mips),
        .ctlwb_in(id_ex_wb_mips), .ctlm_in(id_ex_mem_mips),
        .npc(id_ex_npc_mips), .rdata1(forwarded_rdata1_mips),
        .rdata2(forwarded_rdata2_mips), .s_extend(sign_ext_mips),
        .instr_2016(out_id_ex_2016_mips), .instr_1511(out_id_ex_1511_mips),
        .alusrc(id_ex_ex_mips[0]), .regsdt(id_ex_ex_mips[3]),
        .alu_op(id_ex_ex_mips[2:1]),
        .ctlwb_out_latch(wb_ex_mips), .ctlm_out_latch(m_ex_mips),
        .adder_result_latch(out_adder_ex_mips),
        .alu_result_latch(out_alu_ex_mips),
        .rdata2_out_latch(out_read_data2_ex_mips),
        .muxout_out_latch(out_fivebitmux_ex_mips), .zero_latch(zero_ex_mips)
    );

    memory MEMORY_MIPS_OPT (
        .clk_top(clk_mips), /*.rst_top(rst_mips),*/ .wb_ctlout(wb_ex_mips),
        .m_ctlout(m_ex_mips[2]), .zero_in(zero_ex_mips),
        .mem_read_in(m_ex_mips[1]), .mem_write_in(m_ex_mips[0]),
        .alu_result(out_alu_ex_mips),
        .read_data2_ex_mem(out_read_data2_ex_mips),
        .FiveBitMuxout(out_fivebitmux_ex_mips),
        .read_data_top(out_read_data_mem_mips),
        .mem_alu_result_top(out_alu_mem_mips),
        .WriteData_top(out_WriteData_mem_mips),
        .RegWrite(out_RegWrite_mem_mips),
        .MemToReg_top(out_MemToReg_mem_mips),
        .PCSrs_out(out_PCSrs_mem_mips), .MemWriteReg(out_WriteReg_mem_mips)
    );
endmodule
