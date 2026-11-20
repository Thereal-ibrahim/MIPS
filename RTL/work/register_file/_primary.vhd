library verilog;
use verilog.vl_types.all;
entity register_file is
    port(
        clk             : in     vl_logic;
        rd_addr1        : in     vl_logic_vector(4 downto 0);
        rd_addr2        : in     vl_logic_vector(4 downto 0);
        wr_addr         : in     vl_logic_vector(4 downto 0);
        wr_data         : in     vl_logic_vector(31 downto 0);
        wr_en           : in     vl_logic;
        rd_data1        : out    vl_logic_vector(31 downto 0);
        rd_data2        : out    vl_logic_vector(31 downto 0)
    );
end register_file;
