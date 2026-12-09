module cloz_unit (
input logic [31:0] data_in,
input logic is_clz, 
output logic [5:0] count
);



logic [31:0] data_in_reg;
assign data_in_reg = is_clz ? ~data_in : data_in;

always_comb begin : leading_ones_zeros_counter
    count = 6'd32;
    for (int i = 31 ; i>= 0 ; i--)
        begin
            if ((data_in_reg[i] == 0) && (count == 6'd32))
                count = 31 - i;
        end

end




endmodule