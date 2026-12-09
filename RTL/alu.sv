module alu(
input logic [31:0] src_a,
input logic [31:0] src_b,
input logic [3:0] alu_ctrl,

output logic Z_flag,
output logic [31:0] alu_result,
output logic overflow
);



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

always_comb begin 
    alu_result = 32'b0;
    overflow = 1'b0;
    case (alu_ctrl)
        AND : alu_result = src_a & src_b;
        OR : alu_result = src_a | src_b;
        XOR : alu_result = src_a ^ src_b;
        NOR : alu_result = ~(src_a | src_b);
        ADD, ADDU : begin 
                    alu_result = src_a + src_b;
                    if (alu_ctrl == ADD) overflow = (~(src_a[31] ^ src_b[31])) & (src_a[31] ^ alu_result[31]);
        end
        SUB, SUBU : begin
                    alu_result = src_a - src_b;
                    if (alu_ctrl == SUB)
                    overflow = (src_a[31] ^ src_b[31]) & (src_a[31] ^ alu_result[31]);
        end
        SLT : alu_result = ($signed(src_a) < $signed(src_b));
        SLTU : alu_result = (src_a < src_b);
        default : alu_result = src_a;
    endcase
end

assign Z_flag = (alu_result == 0);




endmodule