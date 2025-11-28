transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/sub.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/add.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/mul.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/div.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/da.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/rl.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/rlc.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/rr.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/rrc.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/pcuadd.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/pcsadd.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/v8051_ALU_module.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/v8051_RAM_module.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/v8051_DEC_module.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/v8051_CTR_module.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/v8051_module.v}
vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/v8051_ROM_module.v}

vlog -vlog01compat -work work +incdir+/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051 {/home/yasmin/Documents/github/quartus_verilog/Processador_8bits_8051/tb_v8051_module.v}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cyclonev_ver -L cyclonev_hssi_ver -L cyclonev_pcie_hip_ver -L rtl_work -L work -voptargs="+acc"  tb_v8051_module

add wave *
view structure
view signals
run -all
