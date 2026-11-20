library verilog;
use verilog.vl_types.all;
entity RAM is
    generic(
        depth           : integer := 3072
    );
    port(
        clk             : in     vl_logic;
        wr_en           : in     vl_logic;
        address         : in     vl_logic_vector(31 downto 0);
        wr_data         : in     vl_logic_vector(31 downto 0);
        rd_data         : out    vl_logic_vector(31 downto 0)
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of depth : constant is 1;
end RAM;
