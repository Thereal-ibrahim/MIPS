library verilog;
use verilog.vl_types.all;
entity instruction_ptr is
    port(
        clk             : in     vl_logic;
        next_program_in : in     vl_logic_vector(31 downto 0);
        next_program_out: out    vl_logic_vector(31 downto 0)
    );
end instruction_ptr;
