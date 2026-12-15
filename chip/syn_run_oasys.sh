rm -rf oasysLogs
rm -rf output/*
rm -rf report/*

mkdir -p oasysLogs
mkdir -p output
mkdir -p report

cd oasysLogs

oasys ../Config/oasys_config.tcl