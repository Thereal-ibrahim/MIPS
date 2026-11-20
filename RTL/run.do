vlib work
vmap work work

vlog -sv alu.sv
vlog -sv ctrl_unit.sv
vlog -sv instruction_ptr.sv
vlog -sv RAM.sv
vlog -sv ROM.sv
vlog -sv register_file.sv
vlog -sv sign_ext.sv
vlog -sv MIPS_TOP.sv
vlog -sv tb_MIPS_TOP.sv

vsim -voptargs="+acc" work.tb_MIPS_TOP

add wave -position insertpoint sim:/tb_MIPS_TOP/dut/*
run -all
