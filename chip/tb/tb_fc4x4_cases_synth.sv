// Compile with +incdir+tb/fc4x4_updated and the synthesized top_cpu_synth.
// Existing simulation scripts can continue to elaborate tb_fc4x4_cases.
`include "tb_fc4x4_cases.sv"

module tb_fc4x4_cases_synth;
    tb_fc4x4_cases regression();
endmodule
