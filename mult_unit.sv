module mult_unit (
input logic [31:0] src_a_mul,
input logic [31:0] src_b_mul,
output logic [31:0] mul_hi_out,
output logic [31:0] mul_lo_out
);

logic [63:0] result;

assign result = $signed(src_a_mul) * $signed(src_b_mul);
assign mul_hi_out = result[63:32];
assign mul_lo_out = result[31:0];

endmodule