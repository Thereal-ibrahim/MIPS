module alu(
input logic [31:0] src_a,
input logic [31:0] src_b,
input logic [2:0] alu_ctrl,

output logic Z_flag,
output logic [31:0] alu_result
);


assign Z_flag = (alu_result == 0);

always_comb begin 
    case (alu_ctrl)
        3'b000 : alu_result = src_a & src_b;
        3'b001 : alu_result = src_a | src_b;
        3'b010 : alu_result = src_a + src_b;
       // 3'b100 : alu_result = src_a & ~src_b;
        //3'b101 : alu_result = src_a | ~src_b;
        3'b110 : alu_result = src_a - src_b;
        3'b111 : alu_result = (src_a < src_b);
        default : alu_result = src_a;
    endcase
end





endmodule