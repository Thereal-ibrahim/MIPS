//instruction ROM
module ROM #( 
parameter depth = 3*1024, //for instructions memory we might overwrite this value for a smaller one
parameter width = 8,
parameter addr_width = $clog2(depth)
)(
input logic [31:0] address, //address from the instruction ptr
output logic [31:0] instruction //read data

);


logic [31:0] mem [0:depth-1];

initial begin 
    $readmemh("C:/Users/DELL/Desktop/My Projects/MIPS/RTL/program2.hex", mem);
end

assign instruction = mem[address];


endmodule


