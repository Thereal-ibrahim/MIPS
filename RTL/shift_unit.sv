module shift_unit (

input logic [31:0] data_in,
input logic [4:0] shift_amt,
input logic [1:0] shift_type,
output logic [31:0] shift_out
);

localparam SLL = 2'b00;
localparam SRL = 2'b01;
localparam SRA = 2'b10;

always_comb begin : shift_logic
    case(shift_type)
        SLL: shift_out = (data_in << shift_amt);
        SRL: shift_out = (data_in >> shift_amt);
        SRA: shift_out = ($signed(data_in) >>> shift_amt);
        default: shift_out = 32'b0;

    endcase
end




endmodule