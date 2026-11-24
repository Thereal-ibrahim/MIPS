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
logic [31:0] wr_data;
logic wr_en_reg;



register_file reg_file_inst(
.clk(clk),
.rd_addr1(instruction[25:21]),
.rd_addr2(instruction[20:16]),
.rd_data1(rd_data1), //src_a for alu
.rd_data2(rd_data2),
.wr_addr(wr_addr),
.wr_data(wr_data),
.wr_en(wr_en_reg)
);




//alu wires
//logic [31:0] src_a;
logic [31:0] src_b;
logic [2:0] alu_ctrl;
logic Z_flag;
logic [31:0] alu_result;

alu alu_inst(
.src_a(rd_data1),
.src_b(src_b),
.alu_ctrl(alu_ctrl),
.Z_flag(Z_flag),
.alu_result(alu_result) //address input to RAM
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
//logic [2:0] alu_ctrl;
logic alu_src;
//logic reg_wr
logic branch;
logic reg_wr_sel;
logic reg_dest;
//logic mem_wr
logic jump;


//.port(wire)

ctrl_unit ctrl_inst(
.operation(operation),
.funct(funct),
.alu_ctrl(alu_ctrl),
.alu_src(alu_src),
.reg_wr(wr_en_reg),
.branch(branch),
.reg_wr_sel(reg_wr_sel),
.reg_dest(reg_dest),
.mem_wr(wr_en_mem),
.jump(jump)
);





assign program_p4 = next_program_out + 4;
assign instr_ptr_src = branch && Z_flag;
assign instr_ptr_branch = (s_ext_imm << 2) + program_p4;
assign next_program_in = jump
                       ? {program_p4[31:28], instruction[25:0], 2'b00} //2'b00 for byte addressability 
                       : instr_ptr_src ? instr_ptr_branch : program_p4;
assign src_b = alu_src ? s_ext_imm : rd_data2;
assign wr_addr = reg_dest ? instruction[15:11] : instruction[20:16];
assign wr_data = reg_wr_sel ? rd_data_mem : alu_result; 
assign operation = instruction[31:26];
assign funct = instruction[5:0];




endmodule