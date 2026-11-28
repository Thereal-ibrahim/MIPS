module div_unit (
input logic [31:0] src_a_div,
input logic [31:0] src_b_div,
output logic [31:0] div_hi_out, //remainder
output logic [31:0] div_lo_out //quotient
);


assign div_hi_out = (src_b_div == 0) ? 32'd0 : $signed(src_a_div) % $signed(src_b_div);
assign div_lo_out = (src_b_div == 0) ? 32'd0 : $signed(src_a_div) / $signed(src_b_div);

endmodule