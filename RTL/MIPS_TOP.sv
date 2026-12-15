module MIPS_TOP 
#(parameter depth = 3*1024 )
    
(
input logic clk //i_rst

);




logic [31:0] program_p4; // program + 4
logic instr_ptr_src;
logic [31:0] instr_ptr_branch;



//instruction ptr wires
logic [31:0] next_program_in;
logic [31:0] next_program_out; //input to instruction mem
logic [4:0] rs, rt, rd;
localparam ra = 31;



instruction_ptr instruction_ptr_inst(
.clk(clk),
//.i_rst(i_rst),
.next_program_in(next_program_in),
.next_program_out(next_program_out) //address input to ROM
);




//instruction memory wires
logic [31:0] instruction;

ROM rom_inst(
.instruction(instruction), //read data
.address(next_program_out[31:0] >> 2) //read address // Convert byte address to word index
);



//register file wires
//logic [4:0] rd_addr1, rd_addr2;
logic [31:0] rd_data1, rd_data2;
logic [4:0] wr_addr;
logic [31:0] wr_data_reg;
logic wr_en_reg;
logic wr_en_reg_gated;
logic is_al; // is and link

register_file reg_file_inst(
.clk(clk),
.rd_addr1(rs),
.rd_addr2(rt),
.rd_data1(rd_data1), //src_a for alu
.rd_data2(rd_data2),
.wr_addr(wr_addr),
.wr_data(wr_data_reg),
.wr_en(wr_en_reg_gated)
);




//alu wires
//logic [31:0] src_a;
logic [31:0] src_b;
logic [3:0] alu_ctrl;
logic Z_flag;
logic [31:0] alu_result;
logic overflow;

alu alu_inst(
.src_a(rd_data1),
.src_b(src_b),
.alu_ctrl(alu_ctrl),
.Z_flag(Z_flag),
.alu_result(alu_result), //address input to RAM
.overflow(overflow)
);




//data memory wires
logic wr_en_mem;
//logic [31:0] address_mem;
//logic [31:0] wr_data_mem;
logic [31:0] rd_data_mem;

RAM #(.depth(depth)) ram_inst
(
.clk(clk),
.wr_en(wr_en_mem),
.address(alu_result),
.wr_data(rd_data2),
.rd_data(rd_data_mem)
);





//sign extension wires
//logic [15:0] imm_in;
logic [31:0] s_ext_imm;

sign_ext sign_ext_inst(
.imm_in(instruction[15:0]),
.s_ext_imm(s_ext_imm)
);



//ctrl_unit wires
logic [5:0] operation;
logic [5:0] funct;
logic [1:0] alu_src;
logic [3:0] branch_condition;
logic [2:0] reg_wr_sel;
logic [1:0] reg_dest;
//logic mem_wr
logic jump;


//.port(wire)
logic hi_wr;
logic lo_wr;
logic [2:0] hi_lo_src;
logic is_unsigned;
logic is_clz;
logic [1:0] shift_type;
logic shift_amt_src;
logic jump2;

ctrl_unit ctrl_inst(
.operation(operation),
.funct(funct),
.rt(rt),
.alu_ctrl(alu_ctrl),
.alu_src(alu_src),
.reg_wr(wr_en_reg),
.branch_condition(branch_condition),
.reg_wr_sel(reg_wr_sel),
.reg_dest(reg_dest),
.mem_wr(wr_en_mem),
.jump(jump),
.jump2(jump2),
.hi_wr(hi_wr),
.lo_wr(lo_wr),
.hi_lo_src(hi_lo_src),
.is_unsigned(is_unsigned),
.is_clz(is_clz),
.shift_type(shift_type),
.shift_amt_src(shift_amt_src)

);





logic [31:0] hi_reg_in;
logic [31:0] lo_reg_in;
logic [31:0] hi_reg_out;
logic [31:0] lo_reg_out;

logic [31:0] mul_hi_out;
logic [31:0] mul_lo_out;
logic [31:0] div_hi_out;
logic [31:0] div_lo_out;


mult_unit mult_inst(
.src_a_mul(rd_data1),
.src_b_mul(rd_data2),
.mul_hi_out(mul_hi_out),
.mul_lo_out(mul_lo_out)
);

div_unit div_inst(
.src_a_div(rd_data1),
.src_b_div(rd_data2),
.div_hi_out(div_hi_out),
.div_lo_out(div_lo_out)
);


hi_lo_reg hi_reg_inst(
.clk(clk),
.hi_lo_in(hi_reg_in),
.hi_lo_wr(hi_wr),
.hi_lo_out(hi_reg_out)
);

hi_lo_reg lo_reg_inst(
.clk(clk),
.hi_lo_in(lo_reg_in),
.hi_lo_wr(lo_wr),
.hi_lo_out(lo_reg_out)
);



logic [31:0] divu_hi_out;
logic [31:0] divu_lo_out;
logic [63:0] dividend;
assign dividend = is_unsigned ? {divu_hi_out, divu_lo_out} : {div_hi_out, div_lo_out};


logic [31:0] mulu_hi_out;
logic [31:0] mulu_lo_out;
logic [63:0] product;
assign product = is_unsigned ? {mulu_hi_out, mulu_lo_out} : {mul_hi_out, mul_lo_out}; 
logic [63:0] adder_out;

adder_64bit adder_64bit_inst(
.a(product),
.b({hi_reg_out, lo_reg_out}),
.sum(adder_out)
);


logic [63:0] sub_out;
sub_64bit sub_64bit_inst(
.a({hi_reg_out, lo_reg_out}),
.b(product),
.diff(sub_out)
);


multu_unit multu_unit_inst(
.src_a_mulu(rd_data1),
.src_b_mulu(rd_data2),
.mulu_hi_out(mulu_hi_out),
.mulu_lo_out(mulu_lo_out)
);

divu_unit divu_inst(
.src_a_divu(rd_data1),
.src_b_divu(rd_data2),
.divu_hi_out(divu_hi_out),
.divu_lo_out(divu_lo_out)
);


logic [5:0] count;
cloz_unit cloz_unit_inst(
.data_in(rd_data1),
.is_clz(is_clz),
.count(count)
);



logic [4:0] shift_amt;
assign shift_amt = shift_amt_src ? rd_data1[4:0] : instruction[10:6];
logic [31:0] shift_out;

shift_unit shift_unit_inst(
.data_in(rd_data2),
.shift_amt(shift_amt),
.shift_type(shift_type),
.shift_out(shift_out)
);





// hi/lo src---> 0 for mul, 1 for div, 2 for reg, 3 for adder_out, 4 for sub_out
localparam MUL2HILO = 3'b000;
localparam DIV2HILO = 3'b001;
localparam REG2HILO = 3'b010;
localparam ADD2HILO = 3'b011;
localparam SUB2HILO = 3'b100;


assign hi_reg_in = (hi_lo_src == MUL2HILO) ? product[63:32] : (hi_lo_src == DIV2HILO) ? dividend[63:32] : (hi_lo_src == REG2HILO) ? rd_data1 : (hi_lo_src == ADD2HILO) ? adder_out[63:32] : (hi_lo_src == SUB2HILO) ? sub_out[63:32] : 32'b0;
assign lo_reg_in = (hi_lo_src == MUL2HILO) ? product[31:0] : (hi_lo_src == DIV2HILO) ? dividend[31:0] : (hi_lo_src == REG2HILO) ? rd_data1 : (hi_lo_src == ADD2HILO) ? adder_out[31:0] : (hi_lo_src == SUB2HILO) ? sub_out[31:0] : 32'b0;



//branch condition parameters
localparam NO_BR = 4'b0000;
localparam BR_EQ = 4'b0001;
localparam BR_NEQ = 4'b0010;
localparam BR_LEZ = 4'b0011;
localparam BR_GTZ = 4'b0100;
localparam BR_LTZ = 4'b0101;
localparam BR_GEZ = 4'b0110;
localparam BR_LTZAL = 4'b0111;
localparam BR_GEZAL = 4'b1000;


logic branch;
assign branch = (branch_condition == BR_EQ)? Z_flag :
                (branch_condition == BR_NEQ)? !Z_flag :
                (branch_condition == BR_LEZ)? ((rd_data1 == 32'b0) | rd_data1[31]) :
                (branch_condition == BR_GTZ)? ((rd_data1 != 32'b0) & !rd_data1[31]) :
                (branch_condition == BR_LTZ) || (branch_condition == BR_LTZAL) ? rd_data1[31] :
                (branch_condition == BR_GEZ) || (branch_condition == BR_GEZAL) ? !rd_data1[31] : 
                0;




assign program_p4 = next_program_out + 4;
assign instr_ptr_src = branch;
assign instr_ptr_branch = (s_ext_imm << 2) + program_p4;
assign next_program_in = jump
                       ? {program_p4[31:28], instruction[25:0], 2'b00} //2'b00 for byte addressability
                       : jump2 ?  rd_data1
                       : instr_ptr_src ? instr_ptr_branch : program_p4;
assign src_b = (alu_src == 'b00) ? rd_data2 :  (alu_src == 'b01) ? s_ext_imm : (alu_src == 'b10) ? {instruction[15:0], 16'b0} : {16'b0, instruction[15:0]};

assign is_al = (branch_condition == BR_GEZAL) || (branch_condition == BR_LTZAL); 
assign wr_en_reg_gated = wr_en_reg & (!is_al | branch); //ai solution for the unconditional write in branch and link instructions (a write should be conditional to the success of the branch condition)

assign wr_addr = (reg_dest == 2'b00) ? rt : (reg_dest == 2'b01) ? rd : ra;

//reg_wr_sel parameteruized
localparam ALU2REG = 3'b000;
localparam MEM2REG = 3'b001;
localparam HI2REG = 3'b010;
localparam LO2REG = 3'b011;
localparam MUL2REG = 3'b100;
localparam CLZ2REG = 3'b101;
localparam SH2REG = 3'b110;
localparam RA2REG = 3'b111;


assign wr_data_reg = (reg_wr_sel == ALU2REG)  ? alu_result :
                     (reg_wr_sel == MEM2REG) ? rd_data_mem : 
                     (reg_wr_sel == HI2REG) ? hi_reg_out : 
                     (reg_wr_sel == LO2REG) ? lo_reg_out : 
                     (reg_wr_sel == MUL2REG) ? mul_lo_out : 
                     (reg_wr_sel == CLZ2REG) ? {26'b0, count} : 
                     (reg_wr_sel == SH2REG) ? shift_out :
                     (reg_wr_sel == RA2REG) ? program_p4 :
                     32'd0; 
assign operation = instruction[31:26];
assign funct = instruction[5:0];
assign rs = instruction[25:21];
assign rt = instruction[20:16];
assign rd = instruction[15:11];









endmodule