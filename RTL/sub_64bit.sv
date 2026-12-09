module sub_64bit (
    input  logic [63:0] a,
    input  logic [63:0] b,
    output logic [63:0] diff
);

    assign diff = a - b;

endmodule
