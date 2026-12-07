#!/usr/bin/env bash
# Run from the project root. Each case uses a fresh simulation process.
set -euo pipefail
cd "$(dirname "$0")"
if [[ -d /Tools/modelsim_dlx/bin ]]; then
    export PATH="/Tools/modelsim_dlx/bin:$PATH"
fi
mode=${1:-rtl}
if (( $# > 1 )) || [[ "$mode" != rtl && "$mode" != synth && "$mode" != nitro && "$mode" != nitro_min ]]; then
    echo "Usage: bash run_light_sensor_cases.sh [rtl|synth|nitro|nitro_min]" >&2
    exit 2
fi
OUT=./build/light_sensor_cases
log_dir=./logs/light_sensor_cases
timing=()
if [[ "$mode" == nitro || "$mode" == nitro_min ]]; then
    # nitro: SDF 최대 지연, nitro_min: SDF 최소 지연 (결과는 *_nitro / *_nitro_min 에 따로 저장)
    OUT+=_$mode
    log_dir+=_$mode
    sdf=${SDF_FILE:-./sdf/cpu.sdf}
    [[ -s "$sdf" ]] || { echo "Missing or empty Nitro SDF: $sdf" >&2; exit 1; }
    if [[ "$mode" == nitro_min ]]; then delay=-sdfmin; else delay=-sdfmax; fi
    timing=(-t 1ps "$delay" "/tb_fc4x4_cases/dut=$sdf")
    sources=(+define+POST_PNR -f ./filelist/nitro_top_cpu.f)
elif [[ "$mode" == synth ]]; then
    OUT+=_synth
    log_dir+=_synth
    [[ -s ./output/top_cpu_synth.v ]] || { echo "Missing or empty synthesized netlist: ./output/top_cpu_synth.v" >&2; exit 1; }
    sources=(-f ./filelist/syn_top_cpu.f)
else
    CELL_MODEL="${CELL_MODEL:-./pnrSrc/etri050_std.v}"
    [[ -s "$CELL_MODEL" ]] || { echo "ERROR: Set CELL_MODEL to the standard cell Verilog file." >&2; exit 1; }
    sources=(-f ./filelist/top_cpu_synth.f ./top/top_if.sv "$CELL_MODEL"
        ./rtl/Buffer_InOut.sv ./tb/tb_top_cpu.sv ./tb/SRAM.sv)
fi
for tool in python3 vlib vlog vsim; do
    command -v "$tool" >/dev/null || { echo "ERROR: Missing $tool"; exit 1; }
done
python3 program/light_sensor_cases_gen.py
LIB="./sim_lib/light_sensor_cases_${mode}_lib"
mkdir -p "$OUT" "$log_dir" ./sim_lib
[[ -d "$LIB" ]] || vlib "$LIB"
vlog -sv +define+GATE_SIM -work "$LIB" "${sources[@]}" ./tb/tb_fc4x4_cases.sv \
    2>&1 | tee "$log_dir/compile.log"
printf 'case,result\n' > "$OUT/summary.csv"
failed=0
for name in baseline directions low_light ambiguous; do
    prefix="program/light_sensor_cases/$name"
    log="$log_dir/$name.log"
    echo "RUNNING $name"
    if vsim -c -onfinish exit -voptargs=+acc "${timing[@]}" -lib "$LIB" tb_fc4x4_cases \
        -wlf "$OUT/$name.wlf" -l "$OUT/${name}_transcript.log" \
        "+DATA=${prefix}_firmware.hex" "+EXPECT=${prefix}_expected.hex" \
        "+LABELS=${prefix}_labels.hex" "+VCD=$OUT/$name.vcd" \
        -do 'onbreak {quit -code 1}; onerror {quit -code 1}; run -all; quit -code 1' \
        2>&1 | tee "$log"; then
        if [[ "$mode" == nitro* ]] && grep -Eiq '(vsim-SDF-[0-9]+|vsim-PLI-[0-9]+|\*\* (Error|Fatal):|timing violation)' "$log"; then
            echo "Review SDF/timing diagnostics in $log" >&2
            printf '%s,FAIL\n' "$name" >> "$OUT/summary.csv"; failed=1
        elif grep -q 'FC4X4 CASE PASS' "$log"; then
            printf '%s,PASS\n' "$name" >> "$OUT/summary.csv"
        else
            printf '%s,FAIL\n' "$name" >> "$OUT/summary.csv"; failed=1
        fi
    else
        printf '%s,FAIL\n' "$name" >> "$OUT/summary.csv"; failed=1
    fi
done
cat "$OUT/summary.csv"
if [[ "$failed" == 0 ]]; then echo 'ALL 4 CASES PASS (16 images)'; fi
exit "$failed"
