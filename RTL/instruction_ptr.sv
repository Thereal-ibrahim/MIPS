module instruction_ptr (

input logic clk,/*i_rst,*/


input logic [31:0] next_program_in,
output logic [31:0] next_program_out

);

initial begin
    next_program_out = 32'd0;
end

always_ff @( posedge clk /*or negedge i_rst*/ ) begin 
    /*if (!i_rst) begin
        next_program_out <= 0;
    end*/
    //else
        next_program_out <= next_program_in;
end



endmodule