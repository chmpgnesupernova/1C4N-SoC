// 정수 CNN 기준 모델 (sw/app/golden.py 와 같은 계산, 12-bit 순환까지 동일)
class soc_ref_model;
    `include "cnn_weights.svh"

    static function int w12(int v);
        v = v & 12'hFFF;
        return (v & 12'h800) ? v - 4096 : v;
    endfunction
    static function int s6(int v);
        v = v & 6'h3F;
        return (v & 6'h20) ? v - 64 : v;
    endfunction

    static function void worker(input bit [7:0] words [128], input int k, output int out [10]);
        bit img [33][32];
        int T [3][8];
        int feat [9], f [10], W [10][10];
        int acc, p, y, kk, v;
        for (int r = 0; r < 33; r++) for (int c = 0; c < 32; c++) img[r][c] = 0;
        for (int i = 0; i < 128; i++)
            for (int b = 0; b < 8; b++) img[i / 4][8 * (i % 4) + b] = words[i][7 - b];
        for (int r = 0; r < 3; r++)
            for (int pt = 0; pt < 8; pt++) begin
                v = 0;
                for (int d = 0; d < 3; d++) if ((pt >> (2 - d)) & 1) v += CONV_W[k][r][d];
                T[r][pt] = w12(v);
            end
        for (int n = 0; n < 9; n++) feat[n] = 0;
        for (int i = 0; i < 15; i++)
            for (int j = 0; j < 15; j++) begin
                acc = CONV_B[k];
                for (int r = 0; r < 3; r++) begin
                    y = 2 * i + r;
                    p = 4 * img[y][2 * j] + 2 * img[y][2 * j + 1] + img[y][2 * j + 2];
                    acc = w12(acc + T[r][p]);
                end
                if (acc > 0) begin
                    kk = (i / 5) * 3 + j / 5;
                    feat[kk] = w12(feat[kk] + acc);
                end
            end
        for (int n = 0; n < 9; n++) begin
            v = feat[n] >>> SHIFT[k];
            f[n] = (v > 31) ? 31 : v;
        end
        f[9] = 0;
        for (int a = 0; a < 10; a++)
            for (int c = 0; c < 10; c++) W[a][c] = (a < 9) ? FC_W[k][a][c] : 0;
        for (int c = 0; c < 10; c++) out[c] = 0;
        for (int a = 0; a < 10; a += 2)
            for (int c = 0; c < 10; c += 2) begin
                out[c]     = w12(out[c]     + w12(s6(f[a]) * s6(W[a][c])     + s6(f[a + 1]) * s6(W[a + 1][c])));
                out[c + 1] = w12(out[c + 1] + w12(s6(f[a]) * s6(W[a][c + 1]) + s6(f[a + 1]) * s6(W[a + 1][c + 1])));
            end
    endfunction

    // Host 분류: bias + 네 부분 점수, 부호 비트 비교 argmax
    static function int predict(input bit [7:0] words [128]);
        int outs [4][10];
        int o [10];
        int score [10];
        int best, cls;
        for (int k = 0; k < 4; k++) begin
            worker(words, k, o);
            for (int c = 0; c < 10; c++) outs[k][c] = o[c];
        end
        for (int c = 0; c < 10; c++)
            score[c] = w12(BIAS[c] + outs[0][c] + outs[1][c] + outs[2][c] + outs[3][c]);
        best = score[0]; cls = 0;
        for (int c = 1; c < 10; c++)
            if (w12(score[c] - best) > 0) begin best = score[c]; cls = c; end
        return cls;
    endfunction
endclass
