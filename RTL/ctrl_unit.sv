module ctrl_unit (

input logic [5:0] operation, //31:26 from the instruction
input logic [5:0] funct, //5:0 from the instruction
input logic [4:0] rt, //20:16 from instruction
output logic [3:0] alu_ctrl,
output logic [1:0] alu_src, // choosing if alu.src_b is straight from regfile.rd2 or the sign extended output
output logic reg_wr, // write enable to register_file (up in load operations)
output logic [3:0] branch_condition, //goes into an AND gate with the Zero flag from the alu
output logic [2:0] reg_wr_sel, //input to mux to choose the source of the data written to the 
output logic [1:0] reg_dest, //input to mux to choose which bits of the instruction should be used for the destination address in the RegFile
output logic mem_wr, // write enable to memory (up in store operations)
output logic jump, 
output logic jump2, //a jump to address saved in a register 
output logic hi_wr,
output logic lo_wr,
output logic [2:0] hi_lo_src,
output logic is_unsigned, //used for determining which product or division output to store (from signed or unsigned operation?)
output logic is_clz,
output logic [1:0] shift_type,
output logic shift_amt_src //1 from register...0 from instruction
);

logic [1:0] alu_op;  


//Operation codes Parameterized
localparam R_type = 6'b000000;
localparam lw = 6'b100011;
localparam sw = 6'b101011;
localparam beq = 6'b000100; //branch equal
localparam bne = 6'b000101; //branch not equal
localparam blez = 6'b000110; //branch less than or equal zero
localparam bgtz = 6'b000111;
localparam REGIMM = 6'b000001;
localparam addi = 6'b001000;
localparam addiu = 6'b001001;
localparam slti = 6'b001010;
localparam sltiu = 6'b001011;
localparam andi = 6'b001100;
localparam ori = 6'b001101;
localparam xori = 6'b001110;
localparam lui = 6'b001111;
localparam j = 6'b000010;
localparam jal = 6'b000011;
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
localparam SLL = 6'b000000;
localparam SRL = 6'b000010;
localparam SRA = 6'b000011;
localparam SLLV = 6'b000100;
localparam SRLV = 6'b000110;
localparam SRAV = 6'b000111;
localparam JR = 6'b001000;
localparam JALR = 6'b001001;



//SPECIAL2 funct
localparam MUL  = 6'b000010;
localparam MADD = 6'b000000;
localparam MSUB = 6'b000100;
localparam MADDU = 6'b000001;
localparam MSUBU = 6'b000101;
localparam CLZ = 6'b100000;
localparam CLO = 6'b100001;



//REGIMM rt
localparam BLTZ = 5'b00000;
localparam BGEZ = 5'b00001;
localparam BLTZAL = 5'b10000;
localparam BGEZAL = 5'b10001;
//more


//reg_wr_sel --> 0 for alu, 1 for mem2reg, 2 hi, 3 for lo, 4 for direct lo result from mul, 5 for lead counter, 6 for shifter, 7 for direct address ra (31) 
localparam ALU2REG = 3'b000;
localparam MEM2REG = 3'b001;
localparam HI2REG = 3'b010;
localparam LO2REG = 3'b011;
localparam MUL2REG = 3'b100;
localparam CLZ2REG = 3'b101;
localparam SH2REG = 3'b110;
localparam RA2REG = 3'b111;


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

logic imm_alu; // an inner flag that indicates the input to an to alu is immediate 
logic [3:0] imm_alu_ctrl;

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



//shifting types parameters
localparam SLL_TYPE = 2'b00;
localparam SRL_TYPE = 2'b01;
localparam SRA_TYPE = 2'b10;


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





always_comb begin : OP_DECODER
    //defaults
    wr_sel = NO_WR;  reg_wr_sel = ALU2REG;  hi_lo_src = 3'b000;
    alu_src = 0;  branch_condition = NO_BR;  jump = 0; jump2 = 0; reg_dest = 2'b0; //20:16...=1 for 15:11
    alu_op = 2'b00; is_unsigned = 0; is_clz = 0; imm_alu = 0; imm_alu_ctrl = 'b0000;
    shift_type = 2'b00; shift_amt_src = 0; 
    
    
    case(operation)
        R_type: begin
                      wr_sel = ((funct == MULT) || (funct == DIV)) || ((funct == MULTU) || (funct == DIVU))? HI_LO_WR : (funct == MTHI) ? HI_WR : (funct == MTLO) ? LO_WR : (funct == JR) ? NO_WR :REG_WR;
                      reg_wr_sel = (funct == MFHI) ? HI2REG : (funct == MFLO) ? LO2REG :
                                   (funct == SLL) || (funct == SLLV) || (funct == SRL) || (funct == SRLV) || (funct == SRA) || (funct == SRAV)? SH2REG :
                                   (funct == JALR) ? RA2REG :
                                    ALU2REG;
                     
                      hi_lo_src = ((funct == MULT) || (funct == MULTU)) ? MUL2HILO : ((funct == DIV) || (funct == DIVU)) ? DIV2HILO : REG2HILO;
                      reg_dest = 2'b1; alu_op = 2'b10; 
                      is_unsigned = ((funct == MULTU) || (funct == DIVU)); 
                      shift_type = (funct == SLL) || (funct == SLLV) ? SLL_TYPE : (funct == SRL) || (funct == SRLV) ? SRL_TYPE : SRA_TYPE;
                      shift_amt_src = ((funct == SLLV) || (funct == SRLV) || (funct == SRAV)) ? 1 : 0;
                      jump2 = (funct == JR) || (funct == JALR) ? 1 : 0; 
                      end
                      
        

        SPECIAL2: begin wr_sel = ((funct == MUL) || (funct == CLZ) || (funct == CLO)) ? REG_WR : ((funct == MADD) || (funct == MADDU)) || ((funct == MSUB) || (funct == MSUBU)) ? HI_LO_WR : NO_WR; 
                        reg_wr_sel = (funct == MUL) ? MUL2REG : CLZ2REG; 
                        reg_dest = 2'b1; // MUL and counter instructions... others don't write into regfile   
                        hi_lo_src = ((funct == MADD) || (funct == MADDU)) ? ADD2HILO : ((funct == MSUB) || (funct == MSUBU)) ? SUB2HILO : 'b000;
                        is_unsigned = ((funct == MADDU) || (funct == MSUBU)); 
                        is_clz = (funct == CLZ);
                        end
                       
       
        lw: begin   wr_sel = REG_WR; alu_src = 2'b01; reg_wr_sel = MEM2REG; end
        sw: begin   wr_sel = MEM_WR; alu_src = 2'b01; end
        beq: begin branch_condition = BR_EQ; alu_op = 2'b01; end
        bne: begin branch_condition = BR_NEQ; alu_op = 2'b01; end
        blez: begin branch_condition = BR_LEZ; alu_op = 2'b01; end
        bgtz: begin branch_condition = BR_GTZ; end
        REGIMM: begin wr_sel = (rt == BLTZAL) || (rt == BGEZAL) ? REG_WR : NO_WR; reg_dest = 2'b10; reg_wr_sel = RA2REG; branch_condition = (rt == BLTZ) ? BR_LTZ : (rt == BGEZ) ? BR_GEZ : (rt == BLTZAL) ? BR_LTZAL : (rt == BGEZAL) ? BR_GEZAL : NO_BR; end


        addi: begin wr_sel = REG_WR; alu_src = 2'b01; reg_wr_sel = ALU2REG; end
        addiu: begin wr_sel = REG_WR; alu_src = 2'b01; reg_wr_sel = ALU2REG; imm_alu = 1; imm_alu_ctrl = ADDU; end
        slti: begin wr_sel = REG_WR; alu_src = 2'b01; reg_wr_sel = ALU2REG; imm_alu = 1; imm_alu_ctrl = SLT; end 
        sltiu: begin wr_sel = REG_WR; alu_src = 2'b01; reg_wr_sel = ALU2REG; imm_alu = 1; imm_alu_ctrl = SLTU; end
        andi: begin wr_sel = REG_WR; alu_src = 2'b11; reg_wr_sel = ALU2REG; imm_alu = 1; imm_alu_ctrl = AND; end
        ori: begin wr_sel = REG_WR; alu_src = 2'b11; reg_wr_sel = ALU2REG; imm_alu = 1; imm_alu_ctrl = OR; end
        xori: begin wr_sel = REG_WR; alu_src = 2'b11; reg_wr_sel = ALU2REG;  imm_alu = 1; imm_alu_ctrl = XOR; end
        lui: begin wr_sel = REG_WR; alu_src = 2'b10; reg_wr_sel = ALU2REG; imm_alu = 1; imm_alu_ctrl = ADD; end
        j: begin jump = 1; end
        jal: begin jump =1; wr_sel = REG_WR; reg_dest = 2'b10; reg_wr_sel = RA2REG; end 
        default: begin  wr_sel = NO_WR; reg_wr_sel = 0; end
    endcase
end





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
    if (imm_alu) alu_ctrl = imm_alu_ctrl;
end

assign reg_wr = wr_sel[3];
assign mem_wr = wr_sel[2];
assign hi_wr = wr_sel[1];
assign lo_wr = wr_sel[0];

endmodule