// Interrupt: EI/DI, 다중 클럭 명령어 중 요청, WFI(IE=1, IE=0), RETI 연속 진입, ira 직접 쓰기
.ORG 0x000
    LIM MAIN/4
    BNEZ addr, addr
.ORG 0x004
ISR:                    // t2 증가, sp 위치에 진입 횟수 기록
    ADDI t2, 1
    SW t2, sp
    ADDI sp, 1
    RETI
.ALIGN 4
MAIN:
    LIM 0x80
    SUB sp, sp
    ADD sp, addr        // sp = 0x200
    SUB t2, t2
    EI                  // irq@~20 이 여기서 받아짐
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    DI                  // 보호 구간 (irq 40-60 은 무시)
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    ADDI t0, 1
    EI                  // 40-60 이 아직 높으면 여기서 진입, 계속 높으면 반복 진입
    LIM 0x40
    MLWX1 addr
    MLWX2 addr
    MMULSW addr         // irq 가 MMULSW 도중 올라옴 (경계에서만 진입)
    MMULSW addr
    WFI                 // IE=1 대기
    DI
    WFI                 // IE=0: 진입 없이 다음 명령
    SUB ira, ira
    ADDI ira, 9         // 사용자 ira 쓰기 (금지 규칙이지만 하드웨어 동작 확인)
    EI
    ADDI t1, 1
    ADDI t1, 1
    ADDI t1, 1
    HALT
.DATA
.ORG 0x100
1 2 3 4 5 6 7 8
