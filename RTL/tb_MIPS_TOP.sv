`timescale 1ns/1ps

module tb_MIPS_TOP;
    logic clk = 1'b0;
   // logic i_rst = 1'b1;

    MIPS_TOP dut (
        .clk(clk)//,
       // .i_rst(i_rst)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("mips.vcd");
        $dumpvars(0, tb_MIPS_TOP);

        //repeat (2) @(posedge clk);
        //i_rst = 1'b0;
        //repeat (2) @(posedge clk);
        //i_rst = 1'b1;

        repeat (20) begin
            @(posedge clk);
            #1 $display(
                "pc=%h instr=%h t0=%h t1=%h t2=%h t3=%h t4=%h t5=%h t6=%h t7=%h s0=%h s1=%h hi=%h lo=%h",
                dut.next_program_out,
                dut.instruction,
                dut.reg_file_inst.regs[8],
                dut.reg_file_inst.regs[9],
                dut.reg_file_inst.regs[10],
                dut.reg_file_inst.regs[11],
                dut.reg_file_inst.regs[12],
                dut.reg_file_inst.regs[13],
                dut.reg_file_inst.regs[14],
                dut.reg_file_inst.regs[15],
                dut.reg_file_inst.regs[16],
                dut.reg_file_inst.regs[17],
                dut.hi_reg_inst.hi_lo_out,
                dut.lo_reg_inst.hi_lo_out
            );
        end

        $finish;
    end
endmodule
