// DONE 을 쓰지 않는 Worker Firmware (TIMEOUT 시험). 0x004 에서 무한 반복.
.ORG 0x000
    LIM LOOP/4
    BNEZ addr, addr
.ORG 0x004
LOOP:
    LIM LOOP/4              // addr = 4 (0 이 아니므로 BNEZ 가 항상 분기)
    BNEZ addr, addr
