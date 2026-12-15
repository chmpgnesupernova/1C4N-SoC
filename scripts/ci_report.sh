#!/usr/bin/env bash
# 보고서용: 보드 전체 시험의 클럭 기록을 CI 로그에 남긴다.
cd "$(dirname "$0")/.."
for d in build/soc/*/; do
  n=$(basename "$d")
  [[ -f "$d/sim.log" ]] || continue
  grep -h "\[tb_soc\]\|PASS soc\|FAIL" "$d/sim.log" | sed "s/^/[report $n] /"
done
for f in build/logs/uvm_soc_*.log; do
  [[ -f "$f" ]] || continue
  grep -h "SB\]\|COV\]\|UVM_ERROR :\|camera frames" "$f" | grep -v "^UVM_INFO @ 0" | sed "s/^/[report $(basename $f .log)] /" | head -60
done
exit 0
