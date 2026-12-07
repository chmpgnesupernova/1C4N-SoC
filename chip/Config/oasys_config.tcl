read_lef ../prm/etri_pdk/NSPL_0p5um_Digital_CMOS_2P3M_5V_V1p1_12T_tech_khu.lef
read_library ../prm/etri_pdk/NSPL_0p5um_Digital_CMOS_2P3M_5V_V1p1_12T_std_tt.lib -target_library default
read_lef ../prm/etri_pdk/NSPL_0p5um_Digital_CMOS_2P3M_5V_V1p1_12T_std.lef

set_target_library default


read_verilog -sv ../top/top_pkg.sv
read_verilog -sv ../top/top_if.sv
read_verilog -sv ../rtl/cpu_pkg.sv

read_verilog -sv ../rtl/ADDER.sv
read_verilog -sv ../rtl/MUL.sv
read_verilog -sv ../rtl/ALU_CORE.sv

read_verilog -sv ../rtl/CPU_CONTROL.sv
read_verilog -sv ../rtl/REGFILE_banked.sv

read_verilog -sv ../rtl/CORE.sv
read_verilog -sv ../rtl/top_cpu_synth.sv
current_design top_cpu_synth

set_max_area 0
synthesize -module top_cpu_synth

read_sdc ../sdc/syn_sdc.sdc
read_vcd -scope tb_top_cpu_check/dut ../build/cpu_check/wave.vcd

optimize

report_timing > ../report/timing.rpt
report_area   > ../report/area.rpt
report_power  > ../report/power.rpt
report_design_metrics > ../report/design_metrics.rpt

write_verilog ../output/top_cpu_synth.v
write_db ../output/cpu_synthDB.odb
exit
