library verilog;
use verilog.vl_types.all;
entity MIPS_TOP is
    generic(
        depth           : integer := 3072
    );
    port(
        clk             : in     vl_logic
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of depth : constant is 1;
end MIPS_TOP;
