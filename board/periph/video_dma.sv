// Video DMA. Captures one camera frame (128 packed words) into an internal
// buffer, then copies it to the Shared RAM address written to DMA_DST.
//   evt_frame: buffer became full (FRAME interrupt source)
//   evt_dma:   copy to Shared RAM finished (DMA interrupt source)
module video_dma import soc_pkg::*; (
    input  logic        clk, rst_n,
    // Camera
    input  logic        cam_vsync,
    input  logic        cam_valid,
    input  logic [7:0]  cam_data,
    // Register bus
    input  logic [9:0]  reg_addr,
    input  logic        reg_we,
    input  logic [11:0] reg_wdata,
    output logic [11:0] reg_rdata,
    // Shared RAM client (write only)
    output logic        m_req,
    output logic [9:0]  m_addr,
    output logic        m_we,
    output logic [11:0] m_wdata,
    input  logic        m_gnt,
    // Interrupt events
    output logic        evt_frame,
    output logic        evt_dma
);
    localparam int N = FRAME_WORDS;          // 128

    logic [7:0]  buffer [0:N-1];
    logic [7:0]  wptr;                       // capture pointer, 0..N
    logic        capturing, full, busy, ovf, err;
    logic [7:0]  rptr;                       // transfer pointer, 0..N-1
    logic [9:0]  dst;
    logic        wr_dst, wr_stat;
    logic [10:0] dst_end;

    assign wr_dst  = reg_we && reg_addr == DMA_DST[9:0];
    assign wr_stat = reg_we && reg_addr == DMA_STAT[9:0];
    assign dst_end = {1'b0, reg_wdata[9:0]} + 11'(N);

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            wptr <= '0; capturing <= 1'b0; full <= 1'b0; busy <= 1'b0;
            ovf <= 1'b0; err <= 1'b0; rptr <= '0; dst <= '0;
            evt_frame <= 1'b0; evt_dma <= 1'b0;
        end else begin
            evt_frame <= 1'b0;
            evt_dma   <= 1'b0;

            // Camera capture
            if (cam_vsync) begin
                if (full) begin
                    ovf       <= 1'b1;        // no room: drop this frame
                    capturing <= 1'b0;
                end else begin
                    capturing <= 1'b1;
                    wptr      <= '0;
                end
            end else if (capturing && cam_valid) begin
                buffer[wptr[6:0]] <= cam_data;
                if (wptr == 8'(N - 1)) begin
                    capturing <= 1'b0;
                    full      <= 1'b1;
                    evt_frame <= 1'b1;
                end
                wptr <= wptr + 8'd1;
            end

            // Host commands
            if (wr_dst && full && !busy) begin
                if (reg_wdata[9:0] < SHARED_BASE[9:0] || dst_end > 11'(MMIO_BASE)) begin
                    err <= 1'b1;
                end else begin
                    busy <= 1'b1;
                    dst  <= reg_wdata[9:0];
                    rptr <= '0;
                end
            end
            if (wr_stat) begin
                if (reg_wdata[0] && !busy) full <= 1'b0;
                if (reg_wdata[2]) ovf <= 1'b0;
                if (reg_wdata[3]) err <= 1'b0;
            end

            // Transfer to Shared RAM, one word per grant
            if (busy && m_gnt) begin
                if (rptr == 8'(N - 1)) begin
                    busy    <= 1'b0;
                    full    <= 1'b0;
                    evt_dma <= 1'b1;
                end
                rptr <= rptr + 8'd1;
            end
        end
    end

    assign m_req   = busy;
    assign m_we    = 1'b1;
    assign m_addr  = dst + {2'b00, rptr};
    assign m_wdata = {4'b0000, buffer[rptr[6:0]]};

    always_comb begin
        if (reg_addr == DMA_STAT[9:0]) reg_rdata = {8'b0, err, ovf, busy, full};
        else                           reg_rdata = '0;
    end
endmodule
