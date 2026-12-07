`timescale 1ns/1ps
// =============================================================================
// etri050_io_sim.v
// Simulation Model for ETRI 0.5um Custom I/O Pad Cells
// Prepared for gate-level functional simulation and SDF back-annotation ($sdf_annotate)
// =============================================================================


// =============================================================================
// PIC -- Simple Input Pad (Bond Pad -> Core Y)
// =============================================================================
`celldefine
module PIC (
    input  wire PAD,
    output wire Y,
    inout wire VDD,
    inout wire VSS
);
    buf (Y, PAD);

    specify
        // Path delay from PAD to Y (annotated by SDF IOPATH PAD Y)
        (PAD => Y) = (0, 0);
    endspecify
endmodule
`endcelldefine

// =============================================================================
// PBCT4 -- Bidirectional Pad (4mA drive variant)
// Core A -> PAD (when OE=1, active high)
// PAD -> Core Y (receiver)
// =============================================================================
`celldefine
module PBCT4 (
    inout  wire PAD,
    input  wire A,
    input  wire OE,
    output wire Y,
    inout wire VDD,
    inout wire VSS
);
    // Tri-state buffer driving pad from core logic input A
    bufif1 (PAD, A, OE);
    // Receiver buffer passing pad state back to core logic Y
    buf (Y, PAD);

    specify
        // Output enable / tri-state timing arcs
        (A => PAD)  = (0, 0);
        (OE => PAD) = (0, 0, 0, 0, 0, 0);
        // Input receiver timing arc
        (PAD => Y)  = (0, 0);
    endspecify
endmodule
`endcelldefine

// =============================================================================
// PBCT8 -- Bidirectional Pad (8mA drive variant)
// =============================================================================
`celldefine
module PBCT8 (
    inout  wire PAD,
    input  wire A,
    input  wire OE,
    output wire Y,
    inout wire VDD,
    inout wire VSS
);
    bufif1 (PAD, A, OE);
    buf (Y, PAD);

    specify
        (A => PAD)  = (0, 0);
        (OE => PAD) = (0, 0, 0, 0, 0, 0);
        (PAD => Y)  = (0, 0);
    endspecify
endmodule
`endcelldefine

// =============================================================================
// POB4 -- Output Pad (4mA drive variant)
// Core A -> PAD
// =============================================================================
`celldefine
module POB4 (
    input  wire A,
    output wire PAD,
    inout wire VDD,
    inout wire VSS
);
    buf (PAD, A);

    specify
        (A => PAD) = (0, 0);
    endspecify
endmodule
`endcelldefine

// =============================================================================
// POB8 -- Output Pad (8mA drive variant)
// =============================================================================
`celldefine
module POB8 (
    input  wire A,
    output wire PAD,
    inout wire VDD,
    inout wire VSS
);
    buf (PAD, A);

    specify
        (A => PAD) = (0, 0);
    endspecify
endmodule
`endcelldefine

// =============================================================================
// POB24 -- Output Pad (24mA high-drive variant)
// =============================================================================
`celldefine
module POB24 (
    input  wire A,
    output wire PAD,
    inout wire VDD,
    inout wire VSS
);
    buf (PAD, A);

    specify
        (A => PAD) = (0, 0);
    endspecify
endmodule
`endcelldefine

// =============================================================================
// PANA -- Analog Pad
// PAD: External bond pad
// PADR: Core-side node connected via ~72.5 ohm series resistor
// In digital simulation: modelled bidirectionally using Verilog tran primitive
// =============================================================================
`celldefine
module PANA (
    inout wire PAD,
    inout wire PADR,
    inout wire VDD,
    inout wire VSS
);
    // Bidirectional pass-through in digital logic simulation
    tran (PAD, PADR);

    specify
        // Delay arcs across the resistor for SDF back-annotation
        (PAD  => PADR) = (0, 0);
        (PADR => PAD)  = (0, 0);
    endspecify
endmodule
`endcelldefine

// =============================================================================
// Physical-only / Ring Power & Filler Cells (No logical functionality)
// Defined with empty module bodies so netlists instantiate them cleanly
// =============================================================================
`celldefine
module PVDD (inout wire VDD,
inout wire VSS);
endmodule
`endcelldefine

`celldefine
module PVSS (inout wire VDD, inout wire VSS);
endmodule
`endcelldefine

`celldefine
module PCORNER ();
endmodule
`endcelldefine

`celldefine
module IOFILLER1 ();
endmodule
`endcelldefine

`celldefine
module IOFILLER10 ();
endmodule
`endcelldefine

`celldefine
module IOFILLER50 ();
endmodule
`endcelldefine
