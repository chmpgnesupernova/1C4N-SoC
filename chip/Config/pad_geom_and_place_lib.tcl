############################################################
# pad_geom_lib.tcl
#
# Pad frame geometry + placement library for accumulator_8bit.
#
# Connectivity (which pad pin ties to which net) is handled
# directly in the Verilog wrapper netlist (accumulator_8bit_padded),
# NOT in this file -- read_verilog already establishes that wiring
# when the netlist is parsed. This file only handles PLACEMENT:
# positioning each pad cell instance at its correct frame location.
#
# Two placement pathways are provided:
#
#   A) NATIVE (recommended, now that real pad LEFs exist):
#      generate_all_pad_constraints -> set_pad_constraint calls,
#      placing whole pad cell instances via Nitro-SoC's own
#      pad-ring machinery (-x_origin/-y_origin/-orientation),
#      then call place_pads to finalize.
#
#   B) LEGACY (pin-coordinate math, from before real LEFs existed):
#      pad_pin_absolute/get_pin_geom/snap_to_track helpers, for
#      placing raw edge pins on the core using measured per-pad-
#      type pin offsets + rotation math. Kept here for reference /
#      cross-checking pathway A's results if needed. No generator
#      proc is wired up for this path currently -- see earlier
#      chat history if you need to regenerate one.
#
# USAGE (from accumulator_flow.tcl), pathway A:
#   source pad_geom_lib.tcl
#   apply_pad_constraints
#   place_pads
#
# EDIT ZONES (marked below):
#   1. pad_geom array       - per-pad-type measured pin geometry (legacy path)
#   2. FRAME MEASUREMENTS   - cavity size, side center origins, pitch
#   3. EDGE_MAP             - side name -> Nitro-SoC -edge integer (VERIFY!)
#   4. PAD_SLOT_MAP         - which pad type/instance goes at each slot
############################################################


############################################################
# 1. PAD_GEOM  --  EDIT HERE if you add/change pad types or
#    remeasure any pin offsets. Only needed for the LEGACY
#    pin-coordinate pathway (B) / cross-checking pin locations
#    inside a placed pad cell -- NOT required for pathway A,
#    since the real LEF's own PIN geometry now handles that.
#
# Single-pin types:   pad_geom(TYPE)          {lx ly W H layer pw pl}
# Multi-pin types:    pad_geom(TYPE)          {W H layer}
#                     pad_geom(TYPE,PINNAME)  {lx ly pw pl}
#
# All units in microns (u), measured relative to each pad's own
# placement bounding-box lower-left corner (pr_boundary / ESD
# corner), with that corner at local (0,0).
############################################################

array set pad_geom {}

set pad_geom(PIC) {114 343.1 122 344.5 MET2 3.2 1.4}

set pad_geom(PBCT4)    {122 344.5 MET2}
set pad_geom(PBCT4,OE) {3.55 343.1 3.2 1.4}
set pad_geom(PBCT4,A)  {18.2 343.1 3.2 1.4}
set pad_geom(PBCT4,Y)  {114 343.1 3.2 1.4}

set pad_geom(PBCT8)    {122 344.5 MET2}
set pad_geom(PBCT8,OE) {3.55 343.1 3.2 1.4}
set pad_geom(PBCT8,A)  {18.2 343.1 3.2 1.4}
set pad_geom(PBCT8,Y)  {114 343.1 3.2 1.4}

set pad_geom(POB4)  {6 343.1 122 344.5 MET2 3.2 1.4}
set pad_geom(POB8)  {6 343.1 122 344.5 MET2 3.2 1.4}
set pad_geom(POB24) {27.1 343.1 122 344.5 MET2 3.2 1.4}

set pad_geom(PANA)       {111.95 344.5 MET2}
set pad_geom(PANA,PADR)  {22.65 343.1 27.2 1.4}
set pad_geom(PANA,PAD)   {54.8 343.1 47.2 1.4}

set pad_geom(PVDD) {26.8 343.1 121.2 344.5 MET2 68.4 1.4}
set pad_geom(PVSS) {13.6 343.1 120 344.5 MET2 94.8 1.4}


############################################################
# 2. FRAME MEASUREMENTS  --  EDIT HERE if you remeasure the
#    frame, change pitch, or the cavity size changes.
#
# All coordinates below are relative to the cavity's lower-left
# corner, which was zeroed to (0,0) during measurement in the
# scratch cell (so core_offset_x/y = 0, no translation needed).
############################################################

set CAVITY_W 1016
set CAVITY_H 1016

set PAD_PITCH 135   ;# measured center-to-center spacing, microns

# Center pad (index 0 of -3..3) origin per side, in microns.
# orient = rotation applied to that side's pads (rotation-only,
# no mirroring, confirmed from the 4 measured origins).
#array set SIDE_CENTER {
#    south {448  -253  north}
#    east  {1269  448  east}
#    north {568  1269  south}
#    west  {-253  568  west}
#}

array set SIDE_CENTER {
    south {448  -344.5  north}
    east  {1016  448  flip_east}
    north {448  1016  south}
    west  {-344.5  448  flip_west}
}


############################################################
# 3. EDGE_MAP  --  EDIT/VERIFY HERE.
#
# set_pad_constraint's -edge takes an integer 0-3, same
# convention family as set_pin_constraints' -edge (where we
# confirmed 0 works without error earlier, but never confirmed
# the full 0-3 mapping to south/east/north/west).
#
# *** VERIFY this mapping before trusting the generated script:
#     place ONE pad with a given -edge value, check which side
#     it actually lands on in the Chip window, and correct the
#     mapping below if needed. ***
############################################################

array set EDGE_MAP {
    south 0
    east  1
    north 2
    west  3
}


############################################################
# 4. PAD_SLOT_MAP  --  EDIT HERE: assign a pad type and a real
#    instance name to each of the 28 slots you want to use.
#    Leave a slot out of this array entirely to leave it
#    unused/spare. Net connectivity is NOT set here -- wire
#    each instance's pins to the right nets directly in the
#    Verilog wrapper (accumulator_8bit_padded) instead; these
#    instance names must match exactly what's in that netlist.
#
# Key format: "side,idx"  where idx runs -3..3 (0 = center pad,
#             matching the measured SIDE_CENTER origin for that side)
# Value format: {pad_type instance_name}
#             instance_name: the actual pad cell instance in your
#                       Verilog netlist that set_pad_constraint
#                       -cells will target for placement.
#
# EXAMPLE STARTER MAPPING (18 signal pins + vdd + vss = 20 of 28 slots)
# *** replace pad_type / instance_name choices below with your
#     real instantiated pad cells ***
############################################################

array set PAD_SLOT_MAP {}



set PAD_SLOT_MAP(south,-3) {PIC u_pad_rst_n}
set PAD_SLOT_MAP(south,-2) {PIC u_pad_clk}
set PAD_SLOT_MAP(south,-1) {POB4 u_pad_sram_adder5}	
set PAD_SLOT_MAP(south,0)  {POB4 u_pad_sram_adder6}
set PAD_SLOT_MAP(south,1)  {POB4 u_pad_sram_adder7}
set PAD_SLOT_MAP(south,2)  {POB4 u_pad_sram_adder8}
set PAD_SLOT_MAP(south,3)  {POB4 u_pad_sram_adder9}

# --- West edge ---
set PAD_SLOT_MAP(west,-3)  {PVDD u_pad_vdd}
set PAD_SLOT_MAP(west,-2)  {PVSS u_pad_vss}
set PAD_SLOT_MAP(west,-1)  {POB4 u_pad_sram_adder0}
set PAD_SLOT_MAP(west,0)  {POB4 u_pad_sram_adder1}
set PAD_SLOT_MAP(west,1)  {POB4 u_pad_sram_adder2}
set PAD_SLOT_MAP(west,2)  {POB4 u_pad_sram_adder3}
set PAD_SLOT_MAP(west,3)  {POB4 u_pad_sram_adder4}


# --- North edge ---
set PAD_SLOT_MAP(north,-3)  {PBCT4 u_pad_data_bus11}
set PAD_SLOT_MAP(north,-2)  {PBCT4 u_pad_data_bus10}
set PAD_SLOT_MAP(north,-1)  {PBCT4 u_pad_data_bus9}
set PAD_SLOT_MAP(north,0)  {PBCT4 u_pad_data_bus8}
set PAD_SLOT_MAP(north,1)  {PBCT4 u_pad_data_bus7}
set PAD_SLOT_MAP(north,2)  {PBCT4 u_pad_data_bus6}
set PAD_SLOT_MAP(north,3)   {PBCT4 u_pad_data_bus5}

# --- East edge ---
set PAD_SLOT_MAP(east,-3)  {POB4 u_pad_memwrite}
set PAD_SLOT_MAP(east,-2)  {POB4 u_pad_inout_sw}
set PAD_SLOT_MAP(east,-1)   {PBCT4 u_pad_data_bus0}
set PAD_SLOT_MAP(east,0)   {PBCT4 u_pad_data_bus1}
set PAD_SLOT_MAP(east,1)  {PBCT4 u_pad_data_bus2}
set PAD_SLOT_MAP(east,2)   {PBCT4 u_pad_data_bus3}
set PAD_SLOT_MAP(east,3)   {PBCT4 u_pad_data_bus4}



############################################################
# GENERATOR CODE  --  do not need to edit below this line
############################################################

# ---- shared position generator (used by both pathways) ----
# Generate (side, idx, ox, oy, orient) for all 28 ring positions,
# stepping by PAD_PITCH along each side's running axis from the
# measured center-pad origin (idx=0).

set CHIP_OFFSET 344.5   ;# shifts cavity-relative coords to chip-absolute (0,0)-(1705,1705) frame

proc generate_pad_positions {} {
    global SIDE_CENTER PAD_PITCH CHIP_OFFSET
    set positions {}
    lassign $SIDE_CENTER(south) sx0 sy0 sorient
    lassign $SIDE_CENTER(north) nx0 ny0 norient
    lassign $SIDE_CENTER(east)  ex0 ey0 eorient
    lassign $SIDE_CENTER(west)  wx0 wy0 worient

    for {set i -3} {$i <= 3} {incr i} {
        lappend positions [list south $i [expr {$sx0 + $i*$PAD_PITCH + $CHIP_OFFSET}] [expr {$sy0 + $CHIP_OFFSET}] $sorient]
        lappend positions [list north $i [expr {$nx0 + $i*$PAD_PITCH + $CHIP_OFFSET}] [expr {$ny0 + $CHIP_OFFSET}] $norient]
        lappend positions [list east  $i [expr {$ex0 + $CHIP_OFFSET}] [expr {$ey0 + $i*$PAD_PITCH + $CHIP_OFFSET}] $eorient]
        lappend positions [list west  $i [expr {$wx0 + $CHIP_OFFSET}] [expr {$wy0 + $i*$PAD_PITCH + $CHIP_OFFSET}] $worient]
    }
    return $positions
}


############################################################
# PATHWAY A (native): set_pad_constraint generation
############################################################

# Build the full list of set_pad_constraint command strings for
# every slot present in PAD_SLOT_MAP. Places whole pad cell
# instances at their measured frame origin/orientation -- the
# real LEF's own PIN geometry handles where the actual pin lands
# within the cell, so no pin-offset math is needed here.
proc generate_all_pad_constraints {} {
    global PAD_SLOT_MAP EDGE_MAP
    set positions [generate_pad_positions]
    set commands {}

    foreach entry $positions {
        lassign $entry side idx ox oy orient
        set key "$side,$idx"
        if {![info exists PAD_SLOT_MAP($key)]} { continue }

        lassign $PAD_SLOT_MAP($key) pad_type instance_name
        set edge $EDGE_MAP($side)

        # cavity origin already zeroed -> frame coords = core coords
     
	set x_a [expr {round($ox * 10000)}]
        set y_a [expr {round($oy * 10000)}]

	#        lappend commands "set_pad_constraint -cells {$instance_name} -edge $edge -x_origin ${x_a}a -y_origin ${y_a}a -orientation $orient -force true"
	 lappend commands "set_pad_constraint -cells {$instance_name} -x_origin ${x_a}a -y_origin ${y_a}a -orientation $orient -force true"
    }
    return $commands
}

# Single-line-callable entry point for use inside run_paced_script
# (which evaluates the flow file one line at a time). Run
# place_pads yourself afterward once constraints are set.
proc apply_pad_constraints {} {
    foreach cmd [generate_all_pad_constraints] {
        puts ">>> $cmd"
        eval $cmd
    }
}

# Print-only helper for reviewing generated commands without
# actually running them.
proc preview_pad_constraints {} {
    foreach cmd [generate_all_pad_constraints] {
        puts $cmd
    }
}


############################################################
# PATHWAY B (legacy): pin-coordinate math helpers
# Kept for reference / cross-checking pathway A's results.
############################################################

# Rotation transform: local pin offset (lx,ly) within a cell of
# size (W,H) instanced at (ox,oy) with the given orientation ->
# absolute (x,y). Rotation-only (no mirrored orientations).
proc pad_pin_absolute {lx ly W H ox oy orient} {
    switch $orient {
        north {set ax [expr {$ox + $lx}];      set ay [expr {$oy + $ly}]}
        south {set ax [expr {$ox + $W - $lx}]; set ay [expr {$oy + $H - $ly}]}
        east  {set ax [expr {$ox + $H - $ly}]; set ay [expr {$oy + $lx}]}
        west  {set ax [expr {$ox + $ly}];      set ay [expr {$oy + $W - $lx}]}
        default {error "pad_pin_absolute: unknown orientation '$orient'"}
    }
    return [list $ax $ay]
}

# Look up {lx ly W H layer pw pl} for a given pad type + pin name
# ("" for single-pin types).
proc get_pin_geom {pad_type pin_name} {
    global pad_geom
    if {$pin_name ne "" && [info exists pad_geom($pad_type,$pin_name)]} {
        lassign $pad_geom($pad_type) W H layer
        lassign $pad_geom($pad_type,$pin_name) lx ly pw pl
    } else {
        lassign $pad_geom($pad_type) lx ly W H layer pw pl
    }
    return [list $lx $ly $W $H $layer $pw $pl]
}

# Snap a coordinate (microns) to the routing track grid
# (start 15000a, step 30000a). Returns angstroms.
proc snap_to_track {coord_um} {
    set coord_a [expr {$coord_um * 10000}]
    set snapped [expr {round(($coord_a - 15000) / 30000.0) * 30000 + 15000}]
    return $snapped
}
