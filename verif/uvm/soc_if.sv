// UVM 테스트벤치 인터페이스
interface cam_if (input logic clk);
    logic       vsync = 0, valid = 0;
    logic [7:0] data  = '0;
endinterface

interface gpio_if (input logic clk);
    logic [11:0] out;
    logic [11:0] in = 12'h001;
endinterface

// 수동 감시용: DMA 가 Shared RAM 에 쓰는 워드와 전송 완료
interface bus_if (input logic clk);
    logic       dma_wr;
    logic [9:0] dma_addr;
    logic [11:0] dma_data;
    logic       dma_done;
    logic       rst_n;
endinterface
