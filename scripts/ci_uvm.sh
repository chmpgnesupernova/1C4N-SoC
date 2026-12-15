#!/usr/bin/env bash
# CI uvm job: UVM_HOME 과 새 Verilator 가 PATH 에 있어야 한다.
set -uo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/logs build/uvm
fail=0
verilator --version
if verilator -Wno-fatal --binary -j "$(nproc)" --top-module hello_uvm +incdir+"$UVM_HOME" \
     +define+UVM_NO_DPI "$UVM_HOME/uvm_pkg.sv" verif/uvm/hello_uvm.sv --Mdir build/uvm/hello \
     > build/logs/uvm_hello_build.log 2>&1 && build/uvm/hello/Vhello_uvm > build/logs/uvm_hello.log 2>&1 \
     && grep -q "UVM runs on Verilator" build/logs/uvm_hello.log; then
  echo "PASS uvm_hello"
else
  echo "FAIL uvm_hello"; tail -n 60 build/logs/uvm_hello_build.log build/logs/uvm_hello.log; fail=1
fi
[[ -f scripts/ci_uvm_steps.sh ]] && source scripts/ci_uvm_steps.sh
bash scripts/ci_report.sh
exit $fail
