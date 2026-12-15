python3 ./tools/program_verify.py ./program/integrity_check.s --dump-hex ./program/firmware.hex

#export PATH="/Tools/modelsim_dlx/bin:$PATH"

LIB_DIR="./sim_lib"
LOG_DIR="./logs"
LIB_NAME="sp_top_cpu_lib"
TOP_TB="tb_top_cpu_check" 

VCD_DIR="./build"
VCD_F="$VCD_DIR/cpu_check/wave.vcd"

FLIST_DIR="./filelist"
FLIST_FILE="$FLIST_DIR/top_cpu.f"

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

vlog -f "$FLIST_FILE" -work "$LIB_DIR/$LIB_NAME" |& tee "$LOG_DIR"/compile.log
vsim -c -voptargs="+acc" -lib "$LIB_DIR/$LIB_NAME" "$TOP_TB" -do "log -r /"$TOP_TB"/*; run -all; quit" |& tee ./logs/vsim.log
rm -f transcript vsim.wlf
