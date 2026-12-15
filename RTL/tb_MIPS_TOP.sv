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

        repeat (500) begin
            @(posedge clk);
            #1 $display(
                "pc=%h instr=%h k0=%h fp=%0d wr_en=%b wr_addr=%0d wr_data=%h s6=%h ra=%h hi=%h lo=%h",
                dut.next_program_out,
                dut.instruction,
                dut.reg_file_inst.regs[26],   // k0: expected value of the current test
                dut.reg_file_inst.regs[30],   // fp: 0 = no failure so far
                dut.wr_en_reg_gated,          // is a register written this cycle?
                dut.wr_addr,                  // which register
                dut.wr_data_reg,              // what value
                dut.reg_file_inst.regs[22],   // s6: flag used by the branch tests
                dut.reg_file_inst.regs[31],   // ra: the link address in the jal/jalr/bgezal tests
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
