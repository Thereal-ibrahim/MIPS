module multu_unit (
input logic [31:0] src_a_mulu,
input logic [31:0] src_b_mulu,
output logic [31:0] mulu_hi_out,
output logic [31:0] mulu_lo_out
);

logic [63:0] result;

assign result = src_a_mulu * src_b_mulu;
assign mulu_hi_out = result[63:32];
assign mulu_lo_out = result[31:0];

endmodule