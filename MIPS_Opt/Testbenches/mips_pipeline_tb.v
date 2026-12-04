`timescale 1ns / 1ps

module mips_pipeline_tb();

        reg clk_mips = 1;
        reg rst_mips;

        mips_pipeline MIPS_PIPELINE_TB (
                .clk_mips(clk_mips),
                .rst_mips(rst_mips)
                );

        always
                #5 clk_mips = ~clk_mips;

        initial
                begin
                rst_mips = 1;

             #55
                rst_mips = 0;

             #300
                $finish;
                end

endmodule
