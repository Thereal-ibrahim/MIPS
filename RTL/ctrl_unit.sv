module ctrl_unit (

input logic [5:0] operation, //31:26 from the instruction
input logic [5:0] funct, //5:0 from the instruction
output logic [2:0] alu_ctrl,
output logic alu_src, // choosing if alu.src_b is straight from regfile.rd2 or the sign extended output
output logic reg_wr, // write enable to register_file (up in load operations)
output logic branch, //goes into an AND gate with the Zero flag from the alu
output logic [2:0] reg_wr_sel, //input to mux to choose the source of the data written to the 
output logic reg_dest, //input to mux to choose which bits of the instruction should be used for the destination address in the RegFile
output logic mem_wr, // write enable to memory (up in store operations)
output logic jump,
output logic mul,
output logic mult,
output logic hi_wr,
output logic lo_wr,
output logic div
);

logic [1:0] alu_op;  


//Operations Values Parameterized
localparam R_type = 6'b000000;
localparam lw = 6'b100011;
localparam sw = 6'b101011;
localparam beq = 6'b000100;
localparam addi = 6'b001000;
localparam j = 6'b000010;
localparam SPECIAL2 = 6'b011100;


//funct values parameterized:
localparam MFHI = 6'b010000;
localparam MFLO = 6'b010010;
localparam MULT = 6'b011000;



//reg_wr_sel --> 0 for alu, 1 for mem2reg, 2 hi, 3 for lo, 4 for direct lo result from mul

always_comb begin : OP_DECODER
    case(operation)
        R_type: begin mul = 0; alu_src = 0 ; reg_wr = (funct != 6'b011010) && (funct != 6'b011000); branch =0 ;
         
         
                reg_wr_sel = (funct == MFHI) ? 'b010 : (funct == MFLO) ? 'b011 : 'b0;
         
         
                reg_dest = 1; mem_wr = 0; jump = 0; alu_op = 2'b10; mult = (funct == 6'b011000); div = (funct == 6'b011010); hi_wr = (funct == 6'b011010) || (funct == 6'b011000); lo_wr = (funct == 6'b011010) || (funct == 6'b011000); end
        
        
        SPECIAL2: begin lo_wr = 'b1; mul = (funct == 6'b000010) ; alu_src =0 ; reg_wr = 1; branch =0 ; 
                    
                    
                    reg_wr_sel = 'b100; 
                    
                    
                    reg_dest = 1; mem_wr = 0; jump = 0; alu_op = 2'b10; mult = 0; hi_wr = 'b0; end
       

        lw: begin lo_wr = 'b0; mul = 0; alu_src = 1; reg_wr = 1; branch = 0; reg_wr_sel = 'b1; reg_dest = 0; mem_wr = 0; jump = 0; alu_op = 2'b00; mult = 0; hi_wr = 'b0; end
        sw: begin lo_wr = 'b0; mul = 0; alu_src = 1; reg_wr = 0; branch = 0; reg_wr_sel = 'bx; reg_dest = 1'bx; mem_wr = 1; jump = 0; alu_op = 2'b00; mult = 0; hi_wr = 'b0; end
        beq: begin lo_wr = 'b0; mul = 0; alu_src = 0; reg_wr = 0; branch = 1; reg_wr_sel = 'bx; reg_dest = 1'bx; mem_wr = 0; jump = 0; alu_op = 2'b01; mult = 0; hi_wr = 'b0; end
        addi: begin lo_wr = 'b0; mul = 0; alu_src = 1; reg_wr = 1; branch = 0; reg_wr_sel = 0; reg_dest = 0; mem_wr = 0; jump = 0; alu_op = 2'b00; mult = 0; hi_wr = 'b0; end
        j: begin lo_wr = 'b0; mul = 0; alu_src = 1'bx; reg_wr = 0; branch = 1'bx; reg_wr_sel = 'bx; reg_dest = 1'bx; mem_wr = 0; jump = 1; alu_op = 2'bxx; mult = 0; hi_wr = 'b0; end
        default: begin lo_wr = 'b0; mul = 0; alu_src = 0; reg_wr = 0; branch = 0; reg_wr_sel = 0; reg_dest = 0; mem_wr = 0; jump = 0; alu_op = 2'b00; mult = 0; hi_wr = 'b0; end
    endcase
end



//ALU_operation Values Parameterized
localparam ADD = 3'b010;
localparam SUB = 3'b110;
localparam AND = 3'b000;
localparam OR = 3'b001;
localparam SLT = 3'b111;

always_comb begin : ALU_DECODER
    casez({alu_op, funct})
        8'b00_?????? : alu_ctrl = ADD;
        8'b?1_?????? : alu_ctrl = SUB;
        8'b1?_100000 : alu_ctrl = ADD;
        8'b1?_100010 : alu_ctrl = SUB;
        8'b1?_100100 : alu_ctrl = AND;
        8'b1?_100101 : alu_ctrl = OR;
        8'b1?_101010 : alu_ctrl = SLT;
        default : alu_ctrl = ADD;
    endcase
end



endmodule