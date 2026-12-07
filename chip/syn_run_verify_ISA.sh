LIB_DIR="./sim_lib"
LOG_DIR="./logs"
LIB_NAME="syn_net_lib"
TOP_TB="tb_top_cpu_check_syn" 

VCD_DIR="./build"
VCD_F="$VCD_DIR/cpu_check/wave_syn.vcd"

FLIST_DIR="./filelist"
FLIST_FILE="$FLIST_DIR/syn_top_cpu.f"

if [ -d "$LIB_DIR/$LIB_NAME" ]; then
    rm -rf "$LIB_DIR/$LIB_NAME"
fi
if [ -f "$LIB_DIR/_info" ]; then
    rm -f "$LIB_DIR/_info"
fi
if [ -f "$VCD_F" ]; then
    rm -f "$VCD_F"
fi

rm -f "$LOG_DIR/compile.log" "$LOG_DIR/sim.log"

mkdir -p "$LIB_DIR"
mkdir -p "$LOG_DIR"
mkdir -p "$VCD_DIR"

vlib "$LIB_DIR/$LIB_NAME"

vlog +define+GATE_SIM -f "$FLIST_FILE" -work "$LIB_DIR/$LIB_NAME" |& tee "$LOG_DIR"/compile.log
vsim -c -voptargs="+acc" -lib "$LIB_DIR/$LIB_NAME" "$TOP_TB" -do "log -r /"$TOP_TB"/*; run -all; quit" |& tee ./logs/vsim.log
rm -f transcript vsim.wlf
