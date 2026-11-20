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

        repeat (30) begin
            @(posedge clk);
            #1 $display(
                "pc=%h instr=%h s0=%h s1=%h s2=%h s3=%h s4=%h s5=%h",
                dut.next_program_out,
                dut.instruction,
                dut.reg_file_inst.regs[16],
                dut.reg_file_inst.regs[17],
                dut.reg_file_inst.regs[18],
                dut.reg_file_inst.regs[19],
                dut.reg_file_inst.regs[20],
                dut.reg_file_inst.regs[21]
            );
        end

        $finish;
    end
endmodule
