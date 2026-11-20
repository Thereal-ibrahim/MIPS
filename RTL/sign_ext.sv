module sign_ext (

input logic [15:0] imm_in,
output logic [31:0] s_ext_imm

);


assign s_ext_imm = {{16{imm_in[15]}}, imm_in};


endmodule