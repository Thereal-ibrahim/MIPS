module register_file(
input logic clk,

input logic [4:0] rd_addr1,rd_addr2,
input logic [4:0] wr_addr,
input logic [31:0] wr_data,
input logic wr_en,

output logic [31:0] rd_data1, rd_data2
);

logic [31:0] regs [0:31];

initial begin
    for (int i = 0; i < 32; i++)
        regs[i] = 32'd0;
end

assign rd_data1 = rd_addr1 != 0 ? regs[rd_addr1]
                                  : 32'd0;

assign rd_data2 = rd_addr2 != 0 ? regs[rd_addr2]
                                  : 32'd0;


always_ff @( posedge clk ) begin
   if(wr_en && wr_addr != 0)
      regs[wr_addr] <= wr_data;
end




endmodule