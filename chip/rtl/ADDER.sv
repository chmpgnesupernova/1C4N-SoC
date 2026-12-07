module ADDER (
    input  logic [11:0] A,
    input  logic [11:0] B,
    input  logic       Cin,
    output logic [11:0] Sum
);

    // Cin selects A+B or A-B. At bit 0 the two Cin terms cancel
    // in the sum, and the carry reduces to a single 2:1 mux.
    wire [11:1] carry;
    assign Sum[0] = A[0] ^ B[0];
    assign carry[1] = B[0] ? A[0] : Cin;

    // Use the same full-adder cell as the ETRI multiplier. A ripple
    // chain avoids explicit group-carry logic; check setup after mapping.
    for (genvar i = 1; i < 11; i = i + 1) begin : gen_add
        FAX1 u_fa (.A(A[i]), .B(B[i] ^ Cin), .CI(carry[i]),
                   .S(Sum[i]), .CO(carry[i+1]));
    end

    // The 12-bit interface only needs the sum at the top bit.
    assign Sum[11] = (A[11] ^ B[11]) ^ (carry[11] ^ Cin);
endmodule

