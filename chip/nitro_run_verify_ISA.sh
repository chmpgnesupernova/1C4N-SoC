#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

log_dir=./logs/nitro_isa
build_dir=./build/nitro_isa
filelist=./filelist/nitro_top_cpu.f
for input in "$filelist" ./Nitro_output/cpu_nitro.v ./sdf/cpu.sdf ./program/firmware.hex ./pnrSrc/etri050_std.v ./pnrSrc/etri050_io_sim.v; do
    if [[ ! -s "$input" ]]; then
        printf 'Missing or empty input: %s\n' "$input" >&2
        exit 1
    fi
done
for tool in vlib vlog vsim; do
    command -v "$tool" >/dev/null || { printf 'Missing tool: %s\n' "$tool" >&2; exit 1; }
done
mkdir -p ./sim_lib "$log_dir" "$build_dir"
# A new library prevents stale compiled models from a previous run.
lib=$(mktemp -d ./sim_lib/nitro_isa_XXXXXXXX)
vlib "$lib"
vlog -sv +define+GATE_SIM -work "$lib" -f "$filelist" 2>&1 | tee "$log_dir/compile.log"
vsim -c -t 1ps -voptargs=+acc -lib "$lib" tb_top_cpu_check_nitro +WAVES \
    -wlf "$build_dir/nitro_isa.wlf" -onfinish exit \
    -do 'onerror {quit -f -code 1}; onbreak {quit -f -code 1}; run -all; quit -f' \
    2>&1 | tee "$log_dir/vsim.log"
if [[ -f wave_nitro_isa.vcd ]]; then
    mv -f -- wave_nitro_isa.vcd "$build_dir/wave_nitro_isa.vcd"
fi
if ! grep -Fq 'ALL 16 ISA INSTRUCTIONS TEST PASS!' "$log_dir/vsim.log"; then
    printf 'ISA test did not reach PASS. See %s/vsim.log\n' "$log_dir" >&2
    exit 1
fi
if grep -Eiq '(vsim-SDF-[0-9]+|vsim-PLI-[0-9]+|\*\* (Error|Fatal):|timing violation)' "$log_dir/vsim.log"; then
    printf 'Functional PASS, but SDF/timing messages require review: %s/vsim.log\n' "$log_dir" >&2
    exit 1
fi
printf 'ISA functional checks passed. Review annotation coverage and timing checks in %s/vsim.log.\n' "$log_dir"
rm -f transcript vsim.wlf