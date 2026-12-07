import top_pkg::*;

// 16 registers. x0 reads 0 and ignores writes. x1-x15 are not reset.
// x11 (ira) has a second write port for interrupt entry; it wins over the
// normal port when both write in the same cycle.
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
    localparam int IRA = 11;
    logic [INT_WIDTH-1:0] rf [1:15];
    wire [15:1] rd_sel, rs_sel;

    // Decode each word once per port. Rd read and write share the select.
    genvar w, b, i;
    generate
    for (w = 1; w <= 15; w = w + 1) begin : gen_word
        localparam logic [3:0] ADDR = w;
        assign rd_sel[w] = (rd_regfile == ADDR);
        assign rs_sel[w] = (rs_regfile == ADDR);
        if (w == IRA) begin : g_ira
            always_ff @(posedge clk) begin
                if (ira_write)
                    rf[w] <= {3'b000, ira_wdata};
                else if (regwrite && rd_sel[w])
                    rf[w] <= WD_regfile;
            end
        end else begin : g_gpr
            always_ff @(posedge clk) begin
                if (regwrite && rd_sel[w])
                    rf[w] <= WD_regfile;
            end
        end
    end

    // x0 has no selected word, so both ports read 0 for address 0.
    for (b = 0; b < INT_WIDTH; b = b + 1) begin : gen_read_bit
        wire [15:1] column;
        for (i = 1; i <= 15; i = i + 1) begin : gen_column
            assign column[i] = rf[i][b];
        end
        assign rd_data[b] = |(rd_sel & column);
        assign rs_data[b] = |(rs_sel & column);
    end
    endgenerate

    assign ira_data = rf[IRA][8:0];
endmodule
