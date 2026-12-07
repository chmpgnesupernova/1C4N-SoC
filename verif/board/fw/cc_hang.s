// DONE 을 쓰지 않는 Worker Firmware (TIMEOUT 시험)
.ALIGN 4
LOOP:
    LIM LOOP/4
    ADDI t0, 1
    BNEZ t0, addr
    BNEZ addr, addr
