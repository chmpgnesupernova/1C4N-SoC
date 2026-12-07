// 오류 시나리오용 Host Firmware: BUS_ERR 와 DMA ERR 를 일부러 만든다.
// 1) BOOT = 0 상태에서 0x100 에 쓰기 -> BUS_ERR. BOOT_CTRL 을 GPIO_OUT 으로 (기대 0x002)
// 2) 프레임 FULL 을 기다린 뒤 DMA_DST = 0x1FF (범위 밖) -> ERR. DMA_STAT 를 GPIO_OUT 으로 (기대 0x009)
.INCLUDE "../map/soc_map.inc"
.ORG 0x000
    LIM 0x40                    // 0x100
    SW addr, addr               // Host SRAM 영역 쓰기 (BOOT = 0 이므로 무시, BUS_ERR)
    LIM BOOT_CTRL/4
    LW t0, addr
    LIM GPIO_OUT/4
    SW t0, addr
.ALIGN 4
WAIT_FULL:
    LIM DMA_STAT/4
    LW t0, addr                 // FULL = bit 0 (다른 비트는 0)
    LIM GOT/4
    BNEZ t0, addr
    LIM WAIT_FULL/4
    BNEZ addr, addr
.ALIGN 4
GOT:
    LIM 0x7F
    SUB t1, t1
    ADD t1, addr
    ADDI t1, 3                  // 0x1FF
    LIM DMA_DST/4
    SW t1, addr
    LIM DMA_STAT/4
    LW t0, addr
    LIM GPIO_OUT/4
    SW t0, addr
    HALT
