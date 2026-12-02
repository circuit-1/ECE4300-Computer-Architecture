module forwarding_unit_execute(
    input wire [4:0] id_ex_rs,
    input wire [4:0] id_ex_rt,

    input wire [4:0] ex_mem_dest,
    input wire [4:0] mem_wb_dest,

    input wire ex_mem_regwrite,
    input wire ex_mem_memtoreg,
    input wire mem_wb_regwrite,

    output reg [1:0] forward_a,
    output reg [1:0] forward_b
);

    always @(*) begin
        // Default: use the values read from the register file.
        forward_a = 2'b00;
        forward_b = 2'b00;

        // Forward the newest result from EX/MEM to ALU input A.
        if (ex_mem_regwrite &&
            !ex_mem_memtoreg &&
            ex_mem_dest != 5'd0 &&
            ex_mem_dest == id_ex_rs) begin

            forward_a = 2'b10;
        end

        // Otherwise, forward from MEM/WB to ALU input A.
        else if (mem_wb_regwrite &&
                 mem_wb_dest != 5'd0 &&
                 mem_wb_dest == id_ex_rs) begin

            forward_a = 2'b01;
        end

        // Forward the newest result from EX/MEM to ALU input B.
        if (ex_mem_regwrite &&
            !ex_mem_memtoreg &&
            ex_mem_dest != 5'd0 &&
            ex_mem_dest == id_ex_rt) begin

            forward_b = 2'b10;
        end

        // Otherwise, forward from MEM/WB to ALU input B.
        else if (mem_wb_regwrite &&
                 mem_wb_dest != 5'd0 &&
                 mem_wb_dest == id_ex_rt) begin

            forward_b = 2'b01;
        end
    end

endmodule
