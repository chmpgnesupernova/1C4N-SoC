import top_pkg::*;

// 12 physical registers, addressed by 4-bit fields.
//   x0        reads 0, writes ignored (no storage)
//   x1-x8     m1-m8, 12-bit
//   x9  ra    10-bit, reads zero-extended, writes keep [9:0]
//   x10 addr  12-bit
//   x11 ira   9-bit, written only by interrupt entry, read only by RETI
//             (ira_data). General reads return 0, general writes ignored.
//   x12 sp    10-bit, like ra
//   x13-x15   not implemented: reads 0, writes ignored
// No register is reset.
module REGFILE (
    input  logic                 clk,
    input  logic [3:0]           rs_regfile,
    input  logic                 regwrite,
    input  logic [3:0]           rd_regfile,
    input  logic [INT_WIDTH-1:0] WD_regfile,
    input  logic                 ira_write,
    input  logic [8:0]           ira_wdata,
    output logic [INT_WIDTH-1:0] rs_data,
    output logic [INT_WIDTH-1:0] rd_data,
    output logic [8:0]           ira_data
);
    localparam int RA = 9;
    localparam int SP = 12;
    localparam int NGPR = 12;            // general words x1-x12 (x11 excluded below)
    localparam int AW = 10;              // ra, sp width

    // A word is general (in both read ports and the write port) unless it is ira.
    function automatic bit is_gpr(int w);
        return w != 11;
    endfunction
    function automatic int width_of(int w);
        return (w == RA || w == SP) ? AW : INT_WIDTH;
    endfunction

    // rf[w] holds the zero-extended value; bits at and above width_of(w) are
    // constant 0 and have no flip-flop.
    wire  [INT_WIDTH-1:0] rf [1:15];
    logic [8:0] ira_q;
    wire [NGPR:1] rd_sel, rs_sel;

    genvar w, b, i;
    generate
    for (w = 1; w <= NGPR; w = w + 1) begin : gen_word
        localparam logic [3:0] ADDR = w;
        localparam int W = width_of(w);
        if (is_gpr(w)) begin : g_gpr
            logic [W-1:0] q;
            assign rd_sel[w] = (rd_regfile == ADDR);
            assign rs_sel[w] = (rs_regfile == ADDR);
            always_ff @(posedge clk)
                if (regwrite && rd_sel[w])
                    q <= WD_regfile[W-1:0];
            if (W < INT_WIDTH) begin : g_ext
                assign rf[w] = {{(INT_WIDTH-W){1'b0}}, q};
            end else begin : g_full
                assign rf[w] = q;
            end
        end else begin : g_ira
            assign rd_sel[w] = 1'b0;
            assign rs_sel[w] = 1'b0;
            assign rf[w] = {3'b000, ira_q};
        end
    end
    for (w = NGPR + 1; w <= 15; w = w + 1) begin : gen_absent
        assign rf[w] = '0;
    end

    // One-hot AND-OR read. Addresses without a select bit (x0, x11, x13-x15)
    // read 0. Upper bits of ra and sp are constant 0 and drop out in synthesis.
    for (b = 0; b < INT_WIDTH; b = b + 1) begin : gen_read_bit
        wire [NGPR:1] column;
        for (i = 1; i <= NGPR; i = i + 1) begin : gen_column
            assign column[i] = rf[i][b];
        end
        assign rd_data[b] = |(rd_sel & column);
        assign rs_data[b] = |(rs_sel & column);
    end
    endgenerate

    always_ff @(posedge clk)
        if (ira_write)
            ira_q <= ira_wdata;
    assign ira_data = ira_q;
endmodule
