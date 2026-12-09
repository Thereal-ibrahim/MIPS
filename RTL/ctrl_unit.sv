module ctrl_unit (

input logic [5:0] operation, //31:26 from the instruction
input logic [5:0] funct, //5:0 from the instruction
output logic [3:0] alu_ctrl,
output logic alu_src, // choosing if alu.src_b is straight from regfile.rd2 or the sign extended output
output logic reg_wr, // write enable to register_file (up in load operations)
output logic branch, //goes into an AND gate with the Zero flag from the alu
output logic [2:0] reg_wr_sel, //input to mux to choose the source of the data written to the 
output logic reg_dest, //input to mux to choose which bits of the instruction should be used for the destination address in the RegFile
output logic mem_wr, // write enable to memory (up in store operations)
output logic jump,
//output logic mul,
//output logic mult,
output logic hi_wr,
output logic lo_wr,
//output logic div,
output logic [2:0] hi_lo_src,
output logic is_unsigned,
output logic is_clz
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


////funct values parameterized:
//R_TYPE
localparam MFHI = 6'b010000;
localparam MFLO = 6'b010010;
localparam MULT = 6'b011000;
localparam MULTU = 6'b011001;
localparam DIV  = 6'b011010;
localparam DIVU  = 6'b011011;
localparam MTHI = 6'b010001;
localparam MTLO = 6'b010011;
//SPECIAL2
localparam MUL  = 6'b000010;
localparam MADD = 6'b000000;
localparam MSUB = 6'b000100;
localparam MADDU = 6'b000001;
localparam MSUBU = 6'b000101;
localparam CLZ = 6'b100000;
localparam CLO = 6'b100001;



//reg_wr_sel --> 0 for alu, 1 for mem2reg, 2 hi, 3 for lo, 4 for direct lo result from mul
localparam ALU2REG = 3'b000;
localparam MEM2REG = 3'b001;
localparam HI2REG = 3'b010;
localparam LO2REG = 3'b011;
localparam MUL2REG = 3'b100;
localparam CLZ2REG = 3'b101;

// hi/lo src---> 0 for mult, 1 for div, 2 for reg, 3 for 64bit adder, 4 for 64bit sub.
localparam MUL2HILO = 3'b000;
localparam DIV2HILO = 3'b001;
localparam REG2HILO = 3'b010;
localparam ADD2HILO = 3'b011;
localparam SUB2HILO = 3'b100;




logic [3:0] wr_sel;

localparam NO_WR = 4'b0000;
localparam REG_WR = 4'b1000;
localparam MEM_WR = 4'b0100;
localparam HI_WR = 4'b0010;
localparam LO_WR = 4'b0001;
localparam HI_LO_WR = 4'b0011;







always_comb begin : OP_DECODER
    //defaults
    wr_sel = NO_WR;  reg_wr_sel = ALU2REG;  hi_lo_src = 3'b000;
    alu_src = 0;  branch = 0;  jump = 0;  reg_dest = 0;  alu_op = 2'b00;
    is_unsigned = 0; is_clz = 0;
    
    
    case(operation)
        R_type: begin
                      wr_sel = ((funct == MULT) || (funct == DIV)) || ((funct == MULTU) || (funct == DIVU))? HI_LO_WR : (funct == MTHI) ? HI_WR : (funct == MTLO) ? LO_WR : REG_WR;
                      reg_wr_sel = (funct == MFHI) ? HI2REG : (funct == MFLO) ? LO2REG : ALU2REG;
                      hi_lo_src = ((funct == MULT) || (funct == MULTU)) ? MUL2HILO : ((funct == DIV) || (funct == DIVU)) ? DIV2HILO : REG2HILO;
                      reg_dest = 1; alu_op = 2'b10; 
                      is_unsigned = ((funct == MULTU) || (funct == DIVU)); 
                      end
                      
        

        SPECIAL2: begin wr_sel = ((funct == MUL) || (funct == CLZ) || (funct == CLO)) ? REG_WR : ((funct == MADD) || (funct == MADDU)) || ((funct == MSUB) || (funct == MSUBU)) ? HI_LO_WR : NO_WR; 
                        reg_wr_sel = (funct == MUL) ? MUL2REG : CLZ2REG; 
                        reg_dest = 1; // MUL and counter instructions... others don't write into regfile   
                        hi_lo_src = ((funct == MADD) || (funct == MADDU)) ? ADD2HILO : ((funct == MSUB) || (funct == MSUBU)) ? SUB2HILO : 'b000;
                        is_unsigned = ((funct == MADDU) || (funct == MSUBU)); 
                        is_clz = (funct == CLZ);
                        end
                       
       
        lw: begin   wr_sel = REG_WR; alu_src = 1; reg_wr_sel = MEM2REG; end
        sw: begin   wr_sel = MEM_WR; alu_src = 1; reg_wr_sel = 'bx; reg_dest = 1'bx; end
        beq: begin  wr_sel = NO_WR; branch = 1; reg_wr_sel = 'bx; reg_dest = 1'bx; alu_op = 2'b01; end
        addi: begin wr_sel = REG_WR; alu_src = 1; reg_wr_sel = ALU2REG; end
        j: begin    wr_sel = NO_WR; alu_src = 1'bx; branch = 1'bx; reg_wr_sel = 'bx; reg_dest = 1'bx;   jump = 1; alu_op = 2'bxx; end
        default: begin  wr_sel = NO_WR; reg_wr_sel = 0; end
    endcase
end



//ALU_operation Values Parameterized
localparam ADD = 4'b0000;
localparam ADDU = 4'b0001;
localparam SUB = 4'b0010;
localparam SUBU = 4'b0011;
localparam AND = 4'b0100;
localparam OR = 4'b0101;
localparam XOR = 4'b0110;
localparam NOR = 4'b0111;
localparam SLT = 4'b1010;
localparam SLTU = 4'b1011 ;

always_comb begin : ALU_DECODER
    casez({alu_op, funct})
        8'b00_?????? : alu_ctrl = ADD;
        8'b?1_?????? : alu_ctrl = SUB;
        8'b1?_100000 : alu_ctrl = ADD;
        8'b1?_100010 : alu_ctrl = SUB;
        8'b1?_100001 : alu_ctrl = ADDU;
        8'b1?_100011 : alu_ctrl = SUBU;
        8'b1?_100100 : alu_ctrl = AND;
        8'b1?_100101 : alu_ctrl = OR;
        8'b1?_100110 : alu_ctrl = XOR;
        8'b1?_100111 : alu_ctrl = NOR;
        8'b1?_101010 : alu_ctrl = SLT;
        8'b1?_101011 : alu_ctrl = SLTU;
        default : alu_ctrl = ADD;
    endcase
end

assign reg_wr = wr_sel[3];
assign mem_wr = wr_sel[2];
assign hi_wr = wr_sel[1];
assign lo_wr = wr_sel[0];

endmodule