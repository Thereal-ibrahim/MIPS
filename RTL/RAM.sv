//byte addressable RAM
//Data memory

module RAM #( 
parameter depth = 3*1024
)
(
input logic clk,
input logic wr_en,
input logic [$clog2(depth)-1:0] address, //read or write
input logic [31:0] wr_data, // words are 32 bits

output logic [31:0] rd_data

);

logic [7:0] mem [0:(depth)-1]; // memory slot width is only 1 byte because it is byte addressable

initial begin
    for (int i = 0; i< depth; i++)
    mem[i] = 0;
end



always_ff @( posedge clk ) begin 
    if(wr_en) 
    {mem[address+3], mem[address+2], mem[address+1], mem[address]} <= wr_data;
end

assign rd_data = {mem[address+3], mem[address+2], mem[address+1], mem[address]};




endmodule