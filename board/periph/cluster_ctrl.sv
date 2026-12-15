// Cluster Controller. Manages the four Worker resets and Local SRAMs:
// LOAD (Worker Firmware from Flash, broadcast), SCATTER (frame from Shared
// RAM, broadcast, then per-worker arguments), RUN (wait for four DONE writes
// or time out), GATHER (16 result words per worker back to Shared RAM).
module cluster_ctrl import soc_pkg::*; (
    input  logic        clk, rst_n,
    // Register bus
    input  logic [9:0]  reg_addr,
    input  logic        reg_we,
    input  logic [11:0] reg_wdata,
    output logic [11:0] reg_rdata,
    // Flash client (read)
    output logic        f_req,
    output logic [11:0] f_addr,
    input  logic        f_gnt,
    input  logic [11:0] f_rdata,
    // Shared RAM client
    output logic        m_req,
    output logic [9:0]  m_addr,
    output logic        m_we,
    output logic [11:0] m_wdata,
    input  logic        m_gnt,
    input  logic [11:0] m_rdata,
    // Workers
    output logic        wrst_n,
    output logic [9:0]  l_addr,
    output logic        l_we,
    output logic [11:0] l_wdata [4],
    input  logic [11:0] l_rdata [4],
    input  logic [3:0]  done_wr,
    // Interrupt event
    output logic        evt_cluster
);
    localparam int NW = 4;

    cc_state_t   state;
    logic        loaded, done_bit, timeout_bit;
    logic [11:0] prog, frame_id, len, idx;
    logic [9:0]  frame;
    logic        have_len;
    logic [3:0]  done_seen;
    logic [16:0] timer;
    logic [1:0]  gk;          // GATHER worker
    logic [3:0]  gj;          // GATHER word
    logic [1:0]  arg_step;    // SCATTER argument writes after the frame
    logic        busy, wr_prog, wr_start, wr_stat;

    assign busy     = state != CC_IDLE;
    assign wr_prog  = reg_we && reg_addr == CC_PROG[9:0];
    assign wr_start = reg_we && reg_addr == CC_START[9:0];
    assign wr_stat  = reg_we && reg_addr == CC_STAT[9:0];

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            state <= CC_IDLE; loaded <= 1'b0; done_bit <= 1'b0; timeout_bit <= 1'b0;
            prog <= '0; frame <= '0; frame_id <= '0; len <= '0; idx <= '0;
            have_len <= 1'b0; done_seen <= '0; timer <= '0; gk <= '0; gj <= '0;
            arg_step <= '0; evt_cluster <= 1'b0;
        end else begin
            evt_cluster <= 1'b0;
            if (reg_we && reg_addr == CC_FRAME[9:0])
                frame <= reg_wdata[9:0];
            if (wr_stat) begin
                if (reg_wdata[2]) done_bit    <= 1'b0;
                if (reg_wdata[3]) timeout_bit <= 1'b0;
            end

            case (state)
            CC_IDLE: begin
                if (wr_prog) begin
                    prog <= reg_wdata; loaded <= 1'b0; have_len <= 1'b0; idx <= '0;
                    state <= CC_LOAD;
                end else if (wr_start && loaded) begin
                    frame_id <= reg_wdata; done_bit <= 1'b0; timeout_bit <= 1'b0;
                    idx <= '0; arg_step <= '0;
                    state <= CC_SCATTER;
                end
            end
            CC_LOAD: if (f_gnt) begin
                if (!have_len) begin
                    len <= f_rdata; have_len <= 1'b1;
                    if (f_rdata == 12'd0) begin loaded <= 1'b1; state <= CC_IDLE; end
                end else begin
                    idx <= idx + 12'd1;
                    if (idx + 12'd1 == len) begin loaded <= 1'b1; state <= CC_IDLE; end
                end
            end
            CC_SCATTER: begin
                if (idx < 12'(FRAME_WORDS)) begin
                    if (m_gnt) idx <= idx + 12'd1;
                end else begin
                    arg_step <= arg_step + 2'd1;
                    if (arg_step == 2'd2) begin
                        done_seen <= '0; timer <= '0;
                        state <= CC_RUN;
                    end
                end
            end
            CC_RUN: begin
                timer <= timer + 17'd1;
                if ((done_seen | done_wr) == 4'hF) begin
                    gk <= '0; gj <= '0;
                    state <= CC_GATHER;
                end else if (timer == 17'(CC_TIMEOUT - 1)) begin
                    timeout_bit <= 1'b1; evt_cluster <= 1'b1;
                    state <= CC_IDLE;
                end
                done_seen <= done_seen | done_wr;
            end
            CC_GATHER: if (m_gnt) begin
                gj <= gj + 4'd1;
                if (gj == 4'd15) begin
                    gk <= gk + 2'd1;
                    if (gk == 2'(NW - 1)) state <= CC_DONE;
                end
            end
            CC_DONE: begin
                done_bit <= 1'b1; evt_cluster <= 1'b1;
                state <= CC_IDLE;
            end
            default: state <= CC_IDLE;
            endcase
        end
    end

    // Workers run only in RUN.
    assign wrst_n = state == CC_RUN;

    // Flash reads in LOAD: first the length word, then the image.
    assign f_req  = state == CC_LOAD;
    assign f_addr = have_len ? prog + 12'd1 + idx : prog;

    // Shared RAM: SCATTER reads the frame, GATHER writes results.
    always_comb begin
        m_req = 1'b0; m_we = 1'b0; m_addr = '0; m_wdata = '0;
        if (state == CC_SCATTER && idx < 12'(FRAME_WORDS)) begin
            m_req  = 1'b1;
            m_addr = frame + idx[9:0];
        end else if (state == CC_GATHER) begin
            m_req   = 1'b1;
            m_we    = 1'b1;
            m_addr  = PARTIAL_BASE[9:0] + {4'b0, gk, gj};
            m_wdata = l_rdata[gk];
        end
    end

    // Local SRAM port (all four share address and write enable).
    always_comb begin
        l_addr = '0; l_we = 1'b0;
        for (int k = 0; k < NW; k++) l_wdata[k] = '0;
        case (state)
        CC_LOAD: begin
            l_addr = idx[9:0];
            l_we   = f_gnt & have_len;
            for (int k = 0; k < NW; k++) l_wdata[k] = f_rdata;
        end
        CC_SCATTER: begin
            if (idx < 12'(FRAME_WORDS)) begin
                l_addr = W_INPUT_BASE[9:0] + idx[9:0];
                l_we   = m_gnt;
                for (int k = 0; k < NW; k++) l_wdata[k] = m_rdata;
            end else begin
                l_we = 1'b1;
                case (arg_step)
                2'd0: begin
                    l_addr = W_ARG_TILE_ID[9:0];
                    for (int k = 0; k < NW; k++) l_wdata[k] = 12'(k);
                end
                2'd1: begin
                    l_addr = W_ARG_FRAME_ID[9:0];
                    for (int k = 0; k < NW; k++) l_wdata[k] = frame_id;
                end
                default: begin
                    l_addr = W_DONE_BASE[9:0];
                    for (int k = 0; k < NW; k++) l_wdata[k] = '0;
                end
                endcase
            end
        end
        CC_GATHER: l_addr = W_OUTPUT_BASE[9:0] + {6'b0, gj};
        default: ;
        endcase
    end

    always_comb begin
        if (reg_addr == CC_STAT[9:0]) reg_rdata = {8'b0, timeout_bit, done_bit, busy, loaded};
        else                          reg_rdata = '0;
    end
endmodule
