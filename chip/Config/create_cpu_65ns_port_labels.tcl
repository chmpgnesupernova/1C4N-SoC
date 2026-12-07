# Port labels for the verified 65 ns cpu_padded pad placement.
# Coordinates are in angstrom, as required by create_stream_text_label.
# Before sourcing, set pad_text_layer to a valid Nitro layer whose TEXT
# stream mapping is GDS layer 47, texttype 0. Apply once per database.
# The stream mapping and write_stream command must be configured separately.

if {![info exists pad_text_layer]} {
    error {Set pad_text_layer to the Nitro layer mapped to GDS TEXT 47/0 first.}
}

foreach {port_name x_angstrom y_angstrom} {
    {rst_n} 4475000 425000
    {clk} 5825000 425000
    {sram_adder[5]} 7175000 425000
    {sram_adder[6]} 8525000 425000
    {sram_adder[7]} 9875000 425000
    {sram_adder[8]} 11225000 425000
    {sram_adder[9]} 12575000 425000
    {VDD} 425000 4475000
    {VSS} 425000 5825000
    {sram_adder[0]} 425000 7175000
    {sram_adder[1]} 425000 8525000
    {sram_adder[2]} 425000 9875000
    {sram_adder[3]} 425000 11225000
    {sram_adder[4]} 425000 12575000
    {data_bus[11]} 4475000 16625000
    {data_bus[10]} 5825000 16625000
    {data_bus[9]} 7175000 16625000
    {data_bus[8]} 8525000 16625000
    {data_bus[7]} 9875000 16625000
    {data_bus[6]} 11225000 16625000
    {data_bus[5]} 12575000 16625000
    {memwrite} 16625000 4475000
    {inout_sw} 16625000 5825000
    {data_bus[0]} 16625000 7175000
    {data_bus[1]} 16625000 8525000
    {data_bus[2]} 16625000 9875000
    {data_bus[3]} 16625000 11225000
    {data_bus[4]} 16625000 12575000
} {
    create_stream_text_label -text $port_name -partition cpu_padded \
        -x $x_angstrom -y $y_angstrom -layer $pad_text_layer
}

puts {Created 28 stream text labels for cpu_padded.}
