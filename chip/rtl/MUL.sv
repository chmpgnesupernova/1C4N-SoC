module MUL (
    input  logic signed [5:0]  a,
    input  logic signed [5:0]  b,
    output logic signed [11:0] p
);

    wire [5:0] pp [0:5];

    wire [11:0] row0, row1;
    wire [11:2] carry;

    wire [1:0] d0, d1, d2, d3, d4, d5;
    wire [1:0] d6, d7, d8, d9, d10, d11;
    wire [1:0] d12, d13, d14, d15;
    wire [1:0] d16, d17, d18, d19;

    // 1. Signed Baugh-Wooley 부분곱 생성
    for (genvar j = 0; j < 6; j = j + 1) begin : rows
        for (genvar i = 0; i < 6; i = i + 1) begin : bits_pp

            if ((i == 5) != (j == 5))
                assign pp[j][i] = ~(a[i] & b[j]);
            else
                assign pp[j][i] = a[i] & b[j];

        end
    end

    // 2. Dadda 압축: 열 높이 최대 4
    HAX1 u_d0 (
        .A(pp[0][4]), .B(pp[1][3]),
        .S(d0[0]), .CO(d0[1])
    );

    FAX1 u_d1 (
        .A(pp[0][5]), .B(pp[1][4]), .CI(pp[2][3]),
        .S(d1[0]), .CO(d1[1])
    );

    HAX1 u_d2 (
        .A(pp[3][2]), .B(pp[4][1]),
        .S(d2[0]), .CO(d2[1])
    );

    FAX1 u_d3 (
        .A(pp[1][5]), .B(pp[2][4]), .CI(pp[3][3]),
        .S(d3[0]), .CO(d3[1])
    );

    // 비트 6의 부호 보정 상수 1을 포함한 연산
    XNOR2X1 u_d4_s (
        .A(pp[4][2]), .B(pp[5][1]), .Y(d4[0])
    );

    OR2X1 u_d4_c (
        .A(pp[4][2]), .B(pp[5][1]), .Y(d4[1])
    );

    FAX1 u_d5 (
        .A(pp[2][5]), .B(pp[3][4]), .CI(pp[4][3]),
        .S(d5[0]), .CO(d5[1])
    );

    // 3. Dadda 압축: 열 높이 최대 3
    HAX1 u_d6 (
        .A(pp[0][3]), .B(pp[1][2]),
        .S(d6[0]), .CO(d6[1])
    );

    FAX1 u_d7 (
        .A(d0[0]), .B(pp[2][2]), .CI(pp[3][1]),
        .S(d7[0]), .CO(d7[1])
    );

    FAX1 u_d8 (
        .A(d0[1]), .B(d1[0]), .CI(d2[0]),
        .S(d8[0]), .CO(d8[1])
    );

    FAX1 u_d9 (
        .A(d1[1]), .B(d2[1]), .CI(d3[0]),
        .S(d9[0]), .CO(d9[1])
    );

    FAX1 u_d10 (
        .A(d3[1]), .B(d4[1]), .CI(d5[0]),
        .S(d10[0]), .CO(d10[1])
    );

    FAX1 u_d11 (
        .A(d5[1]), .B(pp[3][5]), .CI(pp[4][4]),
        .S(d11[0]), .CO(d11[1])
    );

    // 4. Dadda 압축: 열 높이 최대 2
    HAX1 u_d12 (
        .A(pp[0][2]), .B(pp[1][1]),
        .S(d12[0]), .CO(d12[1])
    );

    FAX1 u_d13 (
        .A(d6[0]), .B(pp[2][1]), .CI(pp[3][0]),
        .S(d13[0]), .CO(d13[1])
    );

    FAX1 u_d14 (
        .A(d6[1]), .B(d7[0]), .CI(pp[4][0]),
        .S(d14[0]), .CO(d14[1])
    );

    FAX1 u_d15 (
        .A(d7[1]), .B(d8[0]), .CI(pp[5][0]),
        .S(d15[0]), .CO(d15[1])
    );

    FAX1 u_d16 (
        .A(d8[1]), .B(d9[0]), .CI(d4[0]),
        .S(d16[0]), .CO(d16[1])
    );

    FAX1 u_d17 (
        .A(d9[1]), .B(d10[0]), .CI(pp[5][2]),
        .S(d17[0]), .CO(d17[1])
    );

    FAX1 u_d18 (
        .A(d10[1]), .B(d11[0]), .CI(pp[5][3]),
        .S(d18[0]), .CO(d18[1])
    );

    FAX1 u_d19 (
        .A(d11[1]), .B(pp[4][5]), .CI(pp[5][4]),
        .S(d19[0]), .CO(d19[1])
    );

    // 5. 최종 두 줄 구성
    assign row0 = {
        1'b1,
        d19[1], d18[1], d17[1], d16[1],
        d15[1], d14[1], d13[1], d12[1],
        d12[0], pp[0][1], pp[0][0]
    };

    assign row1 = {
        1'b0, pp[5][5],
        d19[0], d18[0], d17[0], d16[0],
        d15[0], d14[0], d13[0],
        pp[2][0], pp[1][0], 1'b0
    };

    // 6. 최종 합산
    assign p[0] = row0[0];

    HAX1 u_final1 (
        .A(row0[1]), .B(row1[1]),
        .S(p[1]), .CO(carry[2])
    );

    for (genvar k = 2; k < 11; k = k + 1) begin : final_carry

        FAX1 u_fa (
            .A(row0[k]),
            .B(row1[k]),
            .CI(carry[k]),
            .S(p[k]),
            .CO(carry[k+1])
        );

    end

    // row0[11]의 보정 상수 1을 반영
    XNOR2X1 u_final11 (
        .A(row1[11]), .B(carry[11]), .Y(p[11])
    );

endmodule