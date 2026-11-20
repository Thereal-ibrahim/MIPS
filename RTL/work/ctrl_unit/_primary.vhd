library verilog;
use verilog.vl_types.all;
entity ctrl_unit is
    port(
        operation       : in     vl_logic_vector(5 downto 0);
        funct           : in     vl_logic_vector(5 downto 0);
        alu_ctrl        : out    vl_logic_vector(2 downto 0);
        alu_src         : out    vl_logic;
        reg_wr          : out    vl_logic;
        branch          : out    vl_logic;
        mem2reg         : out    vl_logic;
        reg_dest        : out    vl_logic;
        mem_wr          : out    vl_logic;
        jump            : out    vl_logic
    );
end ctrl_unit;
