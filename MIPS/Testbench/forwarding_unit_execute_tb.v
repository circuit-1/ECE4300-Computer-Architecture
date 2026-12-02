`timescale 1ns / 1ps

module forwarding_unit_tb();

        reg [4:0] id_ex_rs_tb;
        reg [4:0] id_ex_rt_tb;
        reg [4:0] ex_mem_dest_tb;
        reg [4:0] mem_wb_dest_tb;

        reg ex_mem_regwrite_tb;
        reg ex_mem_memtoreg_tb;
        reg mem_wb_regwrite_tb;

        wire [1:0] forward_a_tb;
        wire [1:0] forward_b_tb;


        forwarding_unit FORWARDING_UNIT_TB (
                .id_ex_rs(id_ex_rs_tb),
                .id_ex_rt(id_ex_rt_tb),

                .ex_mem_dest(ex_mem_dest_tb),
                .mem_wb_dest(mem_wb_dest_tb),

                .ex_mem_regwrite(ex_mem_regwrite_tb),
                .ex_mem_memtoreg(ex_mem_memtoreg_tb),
                .mem_wb_regwrite(mem_wb_regwrite_tb),

                .forward_a(forward_a_tb),
                .forward_b(forward_b_tb)
                );


        initial
                begin

                // Initial values: no forwarding
                id_ex_rs_tb = 5'd1;
                id_ex_rt_tb = 5'd2;
                ex_mem_dest_tb = 5'd0;
                mem_wb_dest_tb = 5'd0;

                ex_mem_regwrite_tb = 1'b0;
                ex_mem_memtoreg_tb = 1'b0;
                mem_wb_regwrite_tb = 1'b0;

                // Expected:
                // forward_a = 00
                // forward_b = 00

             #50
                // EX/MEM result forwarded to ALU input A
                ex_mem_dest_tb = 5'd1;
                ex_mem_regwrite_tb = 1'b1;
                ex_mem_memtoreg_tb = 1'b0;

                // Expected:
                // forward_a = 10
                // forward_b = 00

             #50
                // EX/MEM result forwarded to ALU input B
                ex_mem_dest_tb = 5'd10;
                id_ex_rt_tb = 5'd10;

                // Expected:
                // forward_a = 00
                // forward_b = 10

             #50
                // MEM/WB result forwarded to ALU input A
                ex_mem_dest_tb = 5'd0;
                ex_mem_regwrite_tb = 1'b0;

                mem_wb_dest_tb = 5'd1;
                mem_wb_regwrite_tb = 1'b1;

                // Expected:
                // forward_a = 01
                // forward_b = 00

             #50
                // MEM/WB result forwarded to ALU input B
                id_ex_rt_tb = 5'd10;
                mem_wb_dest_tb = 5'd10;

                // Expected:
                // forward_a = 00
                // forward_b = 01

             #50
                // EX/MEM has priority over MEM/WB
                id_ex_rs_tb = 5'd1;
                ex_mem_dest_tb = 5'd1;
                ex_mem_regwrite_tb = 1'b1;
                ex_mem_memtoreg_tb = 1'b0;

                mem_wb_dest_tb = 5'd1;
                mem_wb_regwrite_tb = 1'b1;

                // Expected:
                // forward_a = 10
                // forward_b = 01

             #50
                // A load in EX/MEM cannot be forwarded yet
                ex_mem_dest_tb = 5'd1;
                ex_mem_regwrite_tb = 1'b1;
                ex_mem_memtoreg_tb = 1'b1;

                mem_wb_dest_tb = 5'd0;
                mem_wb_regwrite_tb = 1'b0;

                // Expected:
                // forward_a = 00
                // forward_b = 00

             #50
                // Loaded value can be forwarded from MEM/WB
                mem_wb_dest_tb = 5'd1;
                mem_wb_regwrite_tb = 1'b1;

                // Expected:
                // forward_a = 01
                // forward_b = 00

             #50
                // Register zero must not be forwarded
                id_ex_rs_tb = 5'd0;
                id_ex_rt_tb = 5'd0;
                ex_mem_dest_tb = 5'd0;
                mem_wb_dest_tb = 5'd0;
                ex_mem_regwrite_tb = 1'b1;
                ex_mem_memtoreg_tb = 1'b0;
                mem_wb_regwrite_tb = 1'b1;

                // Expected:
                // forward_a = 00
                // forward_b = 00

             #100
                $finish;

                end

endmodule
