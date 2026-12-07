#!/usr/bin/env bash
# 8x8 행렬 연산 어플리케이션 (양자화 FC 레이어 / 센서 스무딩) 실행
#
#   bash fc8x8/run.sh iss      # 펌웨어 생성 + 팀 검증 툴(ISS)로만 확인
#   bash fc8x8/run.sh rtl      # RTL (filelist/top_cpu.f 의 rtl 목록)
#   bash fc8x8/run.sh synth    # 합성 넷리스트 output/top_cpu_synth.v
#   bash fc8x8/run.sh nitro      # Nitro 넷리스트 + SDF 최대 지연 (setup 쪽, 느린 경로)
#   bash fc8x8/run.sh nitro_min  # Nitro 넷리스트 + SDF 최소 지연 (hold 쪽, 빠른 경로)
#   두 번째 인자로 사례 하나만 지정 가능: bash fc8x8/run.sh rtl dense_int
#
# 결과: fc8x8/results/<모드>/<사례>/{compile.log, sim.log, wave.vcd}, fc8x8/results/<모드>/summary.csv
# 모드별 소스 구성은 walsh8x8/run.sh, run_light_sensor_cases.sh 와 같다.
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -d /Tools/modelsim_dlx/bin ]]; then export PATH="/Tools/modelsim_dlx/bin:$PATH"; fi

mode=${1:-rtl}
cases=(dense_int smoothing)
if [[ -n "${2:-}" ]]; then cases=("$2"); fi

# 1) 사례별 펌웨어/정답 생성 + ISS 확인
python3 fc8x8/generate.py
[[ "$mode" == iss ]] && exit 0

# 2) 모드별 소스
cell=${CELL_MODEL:-./pnrSrc/etri050_std.v}
[[ -s "$cell" ]] || { echo "Missing standard cell model: $cell (set CELL_MODEL)" >&2; exit 1; }
sources=(top/top_pkg.sv top/top_if.sv "$cell")
timing=()
case "$mode" in
rtl)
    # filelist/top_cpu.f 의 rtl 줄을 그대로 사용 -> 합성과 같은 RTL
    mapfile -t rtl_files < <(tr -d '\r' < filelist/top_cpu.f | grep -E '^\s*\./rtl/' | sed 's/^\s*//' | grep -v 'Buffer_InOut.sv')
    sources+=("${rtl_files[@]}" tb/tb_top_cpu.sv);;
synth)
    [[ -s output/top_cpu_synth.v ]] || { echo "Missing synthesized netlist: output/top_cpu_synth.v" >&2; exit 1; }
    sources+=(output/top_cpu_synth.v tb/tb_top_cpu.sv);;
nitro|nitro_min)
    sdf=${SDF_FILE:-sdf/cpu.sdf}
    [[ -s "$sdf" ]] || { echo "Missing SDF: $sdf" >&2; exit 1; }
    sources+=(+define+POST_PNR pnrSrc/etri050_io_sim.v Nitro_output/cpu_nitro.v)
    if [[ "$mode" == nitro_min ]]; then delay=-sdfmin; else delay=-sdfmax; fi
    timing=(-t 1ps "$delay" "/tb_fc8x8/dut=$sdf");;
*)
    echo "Usage: bash fc8x8/run.sh [iss|rtl|synth|nitro|nitro_min] [case]" >&2; exit 2;;
esac

# 3) 컴파일 (모드당 한 번)
out=fc8x8/results/$mode
lib=$out/work
mkdir -p "$out"
rm -rf "$lib"
vlib "$lib"
vlog -sv +define+GATE_SIM -work "$lib" "${sources[@]}" rtl/Buffer_InOut.sv tb/SRAM.sv fc8x8/tb_fc8x8.sv \
    2>&1 | tee "$out/compile.log"

# 4) 사례별 실행
printf 'case,result\n' > "$out/summary.csv"
failed=0
for name in "${cases[@]}"; do
    dir=$out/$name
    mkdir -p "$dir"
    echo "RUNNING $mode / $name"
    vsim -c -onfinish exit -voptargs=+acc "${timing[@]}" -lib "$lib" tb_fc8x8 \
        -wlf "$dir/wave.wlf" \
        "+DATA=fc8x8/cases/${name}_firmware.hex" "+EXPECT=fc8x8/cases/${name}_expected.hex" \
        "+CASE=$name" "+VCD=$dir/wave.vcd" \
        -do 'onbreak {quit -code 1}; onerror {quit -code 1}; run -all; quit -code 1' \
        > "$dir/sim.log" 2>&1 || true
    result=FAIL
    if grep -q "FC8X8 TEST PASS" "$dir/sim.log"; then
        result=PASS
        if [[ "$mode" == nitro* ]] && grep -Eiq '(vsim-SDF-[0-9]+|vsim-PLI-[0-9]+|\*\* (Error|Fatal):|timing violation)' "$dir/sim.log"; then
            echo "Review SDF/timing diagnostics in $dir/sim.log" >&2
            result=FAIL
        fi
    fi
    [[ "$result" == PASS ]] || failed=1
    printf '%s,%s\n' "$name" "$result" >> "$out/summary.csv"
    echo "[$result] $name  (log: $dir/sim.log)"
done
rm -f transcript
cat "$out/summary.csv"
exit "$failed"
