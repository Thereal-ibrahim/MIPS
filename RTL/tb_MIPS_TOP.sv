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

        repeat (165) begin
            @(posedge clk);
            #1 $display(
                "pc=%h instr=%h t0=%h t1=%h t2=%h k0=%h fp=%0d v0=%h v1=%h t7=%h hi=%h lo=%h",
                dut.next_program_out,
                dut.instruction,
                dut.reg_file_inst.regs[8],    // t0
                dut.reg_file_inst.regs[9],    // t1
                dut.reg_file_inst.regs[10],   // t2
                dut.reg_file_inst.regs[26],   // k0 (expected value of the current test)
                dut.reg_file_inst.regs[30],   // fp (0 = no failures so far)
                dut.reg_file_inst.regs[2],    // v0
                dut.reg_file_inst.regs[3],    // v1
                dut.reg_file_inst.regs[15],   // t7
                dut.hi_reg_inst.hi_lo_out,
                dut.lo_reg_inst.hi_lo_out
            );
   end

   if (dut.reg_file_inst.regs[30] === 32'd0 &&          // fp
       dut.reg_file_inst.regs[2]  === 32'd0 &&          // v0
       dut.reg_file_inst.regs[3]  === 32'h0000600D &&   // v1
       dut.reg_file_inst.regs[15] === 32'd0)            // t7
       $display("PASS");
   else
       $display("FAIL: fp=%0d (number of the last failed test)", dut.reg_file_inst.regs[30]);

        $finish;
    end
endmodule
