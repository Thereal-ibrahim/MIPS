module divu_unit (
input logic [31:0] src_a_divu,
input logic [31:0] src_b_divu,
output logic [31:0] divu_hi_out, //remainder
output logic [31:0] divu_lo_out //quotient
);


assign divu_hi_out = (src_b_divu == 0) ? 32'd0 : (src_a_divu) % (src_b_divu);
assign divu_lo_out = (src_b_divu == 0) ? 32'd0 : (src_a_divu) / (src_b_divu);

endmodule