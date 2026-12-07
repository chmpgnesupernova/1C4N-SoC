# Source once in Nitro with the final 65 ns cpu_padded database loaded.
# Port coordinates come from cpu_65ns_lvs_ports.gds and are in angstrom.
# Existing stream library and geometry mapping settings are retained.

set port_label_script_dir [file dirname [file normalize [info script]]]

# Use an explicitly selected layer, or find one accepted by Nitro.
if {[info exists pad_text_layer]} {
    set_stream_layer_map -layer $pad_text_layer -type text -gds_map {47:0}
} else {
    set port_label_map_errors {}
    foreach port_label_candidate {PADTXT MET3 M3} {
        if {![catch {
            set_stream_layer_map -layer $port_label_candidate \
                -type text -gds_map {47:0}
        } port_label_map_error]} {
            set pad_text_layer $port_label_candidate
            break
        }
        lappend port_label_map_errors "$port_label_candidate: $port_label_map_error"
    }
    if {![info exists pad_text_layer]} {
        error "No matching Nitro layer found. Select a valid layer with set pad_text_layer. Details: $port_label_map_errors"
    }
}

puts "Stream text mapping: $pad_text_layer -> 47:0"
source [file join $port_label_script_dir create_cpu_65ns_port_labels.tcl]

if {![info exists pad_gds_output]} {
    set pad_gds_output [file join [file dirname $port_label_script_dir] \
        GDS cpu_65ns_nitro_ports.gds]
}
write_stream -file $pad_gds_output -format gds -partition cpu_padded
puts "Wrote $pad_gds_output"
