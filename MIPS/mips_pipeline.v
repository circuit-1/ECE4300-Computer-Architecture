`timescale 1ns / 1ps

// Structural five-stage MIPS pipeline with forwarding and load-use stalls.
module mips_pipeline(
    input wire clk,
    input wire rst
);
    wire [31:0] if_id_instr, if_id_npc;
    wire [31:0] id_ex_npc, id_ex_readdata1, id_ex_readdata2, id_ex_sign_ext;
    wire [1:0] id_ex_wb;
    wire [2:0] id_ex_mem;
    wire [3:0] id_ex_ex;
    wire [4:0] id_ex_rs, id_ex_rt, id_ex_rd;

    wire [1:0] ex_mem_wb;
    wire [2:0] ex_mem_mem;
    wire [31:0] ex_mem_branch_npc, ex_mem_alu_result, ex_mem_rdata2;
    wire [4:0] ex_mem_dest;
    wire ex_mem_zero;

    wire [31:0] mem_wb_read_data, mem_wb_alu_result, writeback_data;
    wire [4:0] mem_wb_dest;
    wire mem_wb_regwrite, mem_wb_memtoreg;
    wire pc_src, stall;
    wire [1:0] forward_a, forward_b;
    wire [31:0] forwarded_rdata1, forwarded_rdata2;

    hazard_detection HAZARD_DETECTION (
        .if_id_opcode(if_id_instr[31:26]),
        .if_id_rs(if_id_instr[25:21]),
        .if_id_rt(if_id_instr[20:16]),
        .id_ex_memread(id_ex_mem[1]),
        .id_ex_rt(id_ex_rt),
        .stall(stall)
    );

    forwarding_unit_execute FORWARDING_UNIT (
        .id_ex_rs(id_ex_rs),
        .id_ex_rt(id_ex_rt),
        .ex_mem_dest(ex_mem_dest),
        .mem_wb_dest(mem_wb_dest),
        .ex_mem_regwrite(ex_mem_wb[1]),
        .ex_mem_memtoreg(ex_mem_wb[0]),
        .mem_wb_regwrite(mem_wb_regwrite),
        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    assign forwarded_rdata1 =
        (forward_a == 2'b10) ? ex_mem_alu_result :
        (forward_a == 2'b01) ? writeback_data : id_ex_readdata1;

    assign forwarded_rdata2 =
        (forward_b == 2'b10) ? ex_mem_alu_result :
        (forward_b == 2'b01) ? writeback_data : id_ex_readdata2;

    fetch FETCH_STAGE (
        .clk(clk), .rst(rst), .stall(stall),
        .ex_mem_pc_src(pc_src), .ex_mem_npc(ex_mem_branch_npc),
        .if_id_instr(if_id_instr), .if_id_npc(if_id_npc)
    );

    decoder DECODE_STAGE (
        .clk_top(clk), .rst_top(rst), .stall(stall),
        .if_id_latch(if_id_instr),
        .RegWrite(mem_wb_regwrite),
        .mem_wb_write_data(writeback_data),
        .wb_write_reg_location(mem_wb_dest),
        .npc_in(if_id_npc), .npc_out(id_ex_npc),
        .id_ex_wb(id_ex_wb), .id_ex_mem(id_ex_mem), .id_ex_ex(id_ex_ex),
        .id_ex_readdata1(id_ex_readdata1),
        .id_ex_readdata2(id_ex_readdata2),
        .id_ex_signExt(id_ex_sign_ext),
        .id_ex_instr_2521(id_ex_rs),
        .id_ex_instr_2016(id_ex_rt),
        .id_ex_instr_1511(id_ex_rd)
    );

    // EX control format: {RegDst, ALUOp1, ALUOp0, ALUSrc}.
    execute EXECUTE_STAGE (
        .clk(clk), .ctlwb_in(id_ex_wb), .ctlm_in(id_ex_mem),
        .npc(id_ex_npc), .rdata1(forwarded_rdata1),
        .rdata2(forwarded_rdata2), .s_extend(id_ex_sign_ext),
        .instr_2016(id_ex_rt), .instr_1511(id_ex_rd),
        .alusrc(id_ex_ex[0]), .regsdt(id_ex_ex[3]),
        .alu_op(id_ex_ex[2:1]),
        .ctlwb_out_latch(ex_mem_wb), .ctlm_out_latch(ex_mem_mem),
        .adder_result_latch(ex_mem_branch_npc),
        .alu_result_latch(ex_mem_alu_result),
        .rdata2_out_latch(ex_mem_rdata2),
        .muxout_out_latch(ex_mem_dest), .zero_latch(ex_mem_zero)
    );

    memory MEMORY_STAGE (
        .clk_top(clk), .wb_ctlout(ex_mem_wb),
        .m_ctlout(ex_mem_mem[2]), .zero_in(ex_mem_zero),
        .mem_read_in(ex_mem_mem[1]), .mem_write_in(ex_mem_mem[0]),
        .alu_result(ex_mem_alu_result),
        .read_data2_ex_mem(ex_mem_rdata2),
        .FiveBitMuxout(ex_mem_dest),
        .read_data_top(mem_wb_read_data),
        .mem_alu_result_top(mem_wb_alu_result),
        .WriteData_top(writeback_data),
        .RegWrite(mem_wb_regwrite),
        .MemToReg_top(mem_wb_memtoreg),
        .PCSrs_out(pc_src), .MemWriteReg(mem_wb_dest)
    );
endmodule
