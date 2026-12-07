read_lef /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/LEF/etri050_tech.lef
read_lef /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/LEF/etri050_std.lef
read_lef /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/LEF/etri050_io.lef
read_library /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/LIB/etri050_std_tt.lib
read_library /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/LIB/etri050_io_characterized.lib
read_library /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/PTF/etri050.ptf

#your design synthesized by Oasys
read_verilog ../output/top_cpu_synth.v
#total chip instancing your design and pads
read_verilog ../pnrSrc/cpu_padded.v

#run after pause
create_chip -xl_area 0a -yb_area 0a -xr_area 1705u -yt_area 1705u -core_site core -xl_margin 0a -yt_margin 0a -orient north -double_backed true -gap 0a

#run after pause
#define region for the core which was instanced as i0 in accumulator_8bit_padded.v
create_floorplan_regions -hiers {i0} -shape {3445000 3445000 13605000 3445000 13605000 13605000 3445000 13605000} -core_cell_util 70
#write_session -directory db/create_floorplan_regions_session
#run after pause

stack_macros

create_power_domain -domain primary -include_scope true
create_supply_port VDD -domain primary -direction in
create_supply_port VSS -domain primary -direction in
create_supply_net -net_name VSS -domain primary -power_net false -convert true
create_supply_net -net_name VDD -domain primary -power_net true -convert true
set_domain_supply_net -domain primary -primary_power_net VDD -primary_ground_net VSS
connect_supply_net VDD -ports {VDD}
connect_supply_net VSS -ports {VSS}

create_tracks -layers MET3 -step 22000a -start 11000a
create_tracks -layers MET2 -step 32000a -start 11000a
create_tracks -layers MET1 -step 30000a -start 11000a

report_tracks -type preferred 

create_pg_rails  -xl_area 3465000 -yb_area 3700000 -xr_area 13585000 -yt_area 13605000 -nets {VDD VSS} -layer MET1 -width 0.14 
create_pg_rings -nets "VDD VSS" -layers "MET1 MET2" -widths 4u -spacing 2.2u  -xl_area 3507000 -yb_area 3507000 -xr_area 13543000 -yt_area 13543000 -location internal -insert_vias false
insert_pg_vias -report_errors no -xl_area 3445000 -yb_area 3445000 -xr_area 13605000 -yt_area 13605000 

#run after pause



source ../Config/pad_geom_and_place_lib.tcl
apply_pad_constraints
place_pads


create_corner_cells -lib_cell PCORNER -x_offset 915000 -y_offset 915000


config_lib_vias -reset curr_selection

config_lib_vias -exact_selection {mincut VIA1}
config_lib_vias -exact_selection {mincut VIA2}

config_lib_vias -exact_selection {regular VIA1 M2_M1}
config_lib_vias -exact_selection {regular VIA2 M3_M2}

config_lib_vias -use_asymmetrical false
config_lib_vias -use_bar false
config_lib_vias -use_4cut false

config_lib_vias -select true


config_route_global -category user_defined
config_route_global -name gr_full_timing_update_thresh -value 0.0

read_constraint ../sdc/pad_sdc.sdc

set_input_transition -transition 1 -ports_pins [all_inputs]
# chip density command (a little more effective, you should try as highest value possible to make the chip compact)
config_place_timing -name max_utilization -val 70
# run after pause
run_place_timing -effort high
#write_session -directory db/run_place_timing_session
#if write_session ... is enabled, you can restart from this location by replacing write_session with read_session.

#run after pause
route_global -xl_area 3445000 -yb_area 3445000 -xr_area 13605000 -yt_area 13605000

#write_session -directory db/route_global_session
#run after pause

run_clock_timing 
#write_session -directory db/run_clock_timing_session

# run after pause
run_route_timing -skip_stages dvia
#write_session -directory db/run_route_timing_session
#run after pause
route_final
#write_session -directory db/route_final_session

insert_pad_filler_without_row -partition cpu_padded -lib_cells {IOFILLER1 IOFILLER10 IOFILLER50} -orient north

#place this by finding and editing dense area bound to fill the gaps
place_filler_cells -lib_cells {FILLX1 FILLX2 FILLX3 FILLX4} -xl_area 3465000 -yb_area 3700000 -xr_area 13585000 -yt_area 13605000 -filler_set_prefix false
source /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/nitro_setup/clean_up_fillers.tcl
prune_floating_fillers 256000

#The lef layout is reconstructed to final gds format to be saved
config_stream_lib  -private {/mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/GDS/std_cells.gds /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/GDS/PIC.gds /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/GDS/PCORNER.gds /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/GDS/PANA.gds /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/GDS/POB4.gds /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/GDS/POB8.gds /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/GDS/POB24.gds /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/GDS/PBCT4.gds /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/GDS/PBCT8.gds /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/GDS/PVDD.gds /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/GDS/PVSS.gds /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/GDS/IOFILLER1.gds /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/GDS/IOFILLER10.gds /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/GDS/IOFILLER50.gds}

source /mnt/NewHDD/home/vlsiadmin/TannerEDA/TannerTools_v2021.2/Process/Etri_500nm/pdk_digital/nitro_setup/layermap_converted_to_nitro_commands.tcl

# save gds
config_write_stream -traverse_subpartitions true -unresolved_cells LEF -port_property_number 10
write_stream -file ../GDS/cpu.gds -format gds 


#run after pause
#timing delay file to be annotated later on accumulator_8bit_synth_nitro.v 
write_sdf ../sdf/cpu.sdf -skip_backslash true

write_verilog -file "../Nitro_output/cpu_nitro.v"






