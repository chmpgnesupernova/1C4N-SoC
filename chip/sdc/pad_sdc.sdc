create_clock -name clk_int -period 65.0 [get_pins {u_pad_clk/Y}]

set data_inputs [remove_from_collection [all_inputs] [get_ports clk_int]]
set_clock_uncertainty -setup 5.0 [get_clocks clk_int]
set_clock_uncertainty -hold 1.0 [get_clocks clk_int]
set_clock_latency -source 2.5 [get_clocks clk_int]


set_input_delay -clock clk_int 5.5 $data_inputs
set_output_delay -clock clk_int 5.5 [all_outputs]
