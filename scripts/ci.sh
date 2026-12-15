#!/usr/bin/env bash
# CI 진입점. 각 단계의 결과를 build/logs/ 에 남기고, 하나라도 실패하면 1 로 끝난다.
set -uo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/logs
fail=0
run() {  # run <이름> <명령...>
  local name=$1; shift
  if "$@" > "build/logs/$name.log" 2>&1; then
    echo "PASS $name: $(tail -n 1 "build/logs/$name.log")"
  else
    echo "FAIL $name"; grep -v "^\[FAIL\].*partial worker" "build/logs/$name.log" | head -n 200; fail=1
  fi
}
[[ -f scripts/ci_steps.sh ]] && source scripts/ci_steps.sh
bash scripts/ci_report.sh
exit $fail
