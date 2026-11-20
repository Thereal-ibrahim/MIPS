library verilog;
use verilog.vl_types.all;
entity ROM is
    generic(
        depth           : integer := 3072;
        width           : integer := 8;
        addr_width      : vl_notype
    );
    port(
        address         : in     vl_logic_vector(31 downto 0);
        instruction     : out    vl_logic_vector(31 downto 0)
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of depth : constant is 1;
    attribute mti_svvh_generic_type of width : constant is 1;
    attribute mti_svvh_generic_type of addr_width : constant is 3;
end ROM;
