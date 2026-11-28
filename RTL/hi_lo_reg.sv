module hi_lo_reg(
input clk,
input logic [31:0] hi_lo_in,
input logic hi_lo_wr,
output logic [31:0] hi_lo_out
);

logic [31:0] register;
initial register = 32'd0;

always_ff @(posedge clk) begin
    if(hi_lo_wr) begin
        register <= hi_lo_in;
    end


end



assign hi_lo_out = register;


endmodule