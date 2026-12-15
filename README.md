# MIPS Processor

A 32-bit MIPS-style processor written in SystemVerilog. The RTL integrates instruction fetch, decode, register and memory access, ALU operations, and HI/LO arithmetic in `MIPS_TOP`.

## Features

- R-type arithmetic and logical operations, including signed and unsigned variants
- Immediate arithmetic/logical operations, loads, and stores
- Conditional branches and direct/register-based jumps, including link variants
- Fixed and variable shifts
- HI/LO moves, multiply/divide, multiply-accumulate, and multiply-subtract
- Leading-zero and leading-one counts

## RTL overview

| File | Purpose |
| --- | --- |
| `RTL/MIPS_TOP.sv` | Processor top-level and datapath interconnect |
| `RTL/ctrl_unit.sv` | Instruction decode and control-signal generation |
| `RTL/alu.sv`, `RTL/shift_unit.sv` | ALU and shift operations |
| `RTL/register_file.sv`, `RTL/hi_lo_reg.sv` | General-purpose and HI/LO registers |
| `RTL/ROM.sv`, `RTL/RAM.sv` | Instruction and data memories |
| `RTL/mult_unit.sv`, `RTL/multu_unit.sv` | Signed and unsigned multiplication |
| `RTL/div_unit.sv`, `RTL/divu_unit.sv` | Signed and unsigned division |
| `RTL/adder_64bit.sv`, `RTL/sub_64bit.sv` | 64-bit HI/LO arithmetic |
| `RTL/cloz_unit.sv` | Leading-zero/leading-one count |
| `RTL/instruction_ptr.sv`, `RTL/sign_ext.sv` | Instruction pointer and immediate sign extension |
| `RTL/tb_MIPS_TOP.sv` | Simulation testbench |
| `RTL/run.do` | ModelSim compilation and simulation script |

## Run the simulation

1. Open ModelSim with `RTL` as the working directory.
2. Run:

   ```tcl
   do run.do
   ```

The script compiles the RTL and testbench, starts `tb_MIPS_TOP`, and runs the simulation. The testbench executes 500 clock cycles and prints a `PASS` or `FAIL` result.

The ROM currently loads `program4.hex` using an absolute path in `RTL/ROM.sv`. Update that `$readmemh` path if the project is located elsewhere.

## Program images

Instruction memory images are stored in `RTL/program*.hex`. The ROM is currently configured to load `program4.hex`.
