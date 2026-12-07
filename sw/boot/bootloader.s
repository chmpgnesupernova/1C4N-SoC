// 1C4N 부트로더 (Boot ROM, BOOT = 1 에서 0x000 부터 실행)
// 1) POST: Shared RAM 0x200-0x3BF 에 0x555, 0xAAA 를 쓰고 읽어 비교. 실패 시 GPIO_OUT = 0xFFF, HALT
// 2) Flash 0x000 의 Host Firmware 를 Host SRAM 0x000 부터 복사 (BOOT = 1 이라 쓰기는 Host SRAM 으로)
// 3) Flash 0x200 의 User Data 를 Shared RAM 0x260 부터 복사
// 4) BOOT_CTRL = 0: Host 리셋, Host SRAM 0x000 부터 실행
// 레지스터: t0 = 남은 길이, t1 = 목적지, t2 = 패턴, m1 = 읽은 값, m2 = 1, m3 = 검사 주소, m4 = 남은 개수
.INCLUDE "../map/soc_map.inc"

.ORG 0x000
    SUB m2, m2
    ADDI m2, 1                  // m2 = 1

    // 패턴 0x555 = 0x3FC + 0x158 + 1
    LIM 0xFF
    SUB t2, t2
    ADD t2, addr
    LIM 0x56
    ADD t2, addr
    ADDI t2, 1
    LIM POST_PASS/4
    SUB ra, ra
    ADD ra, addr                // ra = 첫 패턴이 끝난 뒤 갈 곳
    LIM POST/4
    BNEZ addr, addr

.ALIGN 4
POST:                           // 패턴 t2 를 전체에 쓰고 다시 읽어 비교
    LIM SHARED_BASE/4
    SUB m3, m3
    ADD m3, addr
    LIM SHARED_SIZE/4
    SUB m4, m4
    ADD m4, addr                // 448
.ALIGN 4
POST_W:
    SW t2, m3
    ADDI m3, 1
    SUB m4, m2
    LIM POST_W/4
    BNEZ m4, addr
    LIM SHARED_BASE/4
    SUB m3, m3
    ADD m3, addr
    LIM SHARED_SIZE/4
    SUB m4, m4
    ADD m4, addr
.ALIGN 4
POST_R:
    LW m1, m3
    SUB m1, t2
    LIM POST_FAIL/4
    BNEZ m1, addr
    ADDI m3, 1
    SUB m4, m2
    LIM POST_R/4
    BNEZ m4, addr
    BNEZ ra, ra                 // 패턴 하나 끝

.ALIGN 4
POST_PASS:
    ADD t2, t2                  // 0xAAA
    LIM COPY_HOST/4
    SUB ra, ra
    ADD ra, addr
    LIM POST/4
    BNEZ addr, addr

.ALIGN 4
POST_FAIL:
    SUB t0, t0
    SUB t0, m2                  // 0xFFF
    LIM GPIO_OUT/4
    SW t0, addr
    HALT

// ---- Host Firmware: Flash 0x000 -> Host SRAM 0x000 ----
.ALIGN 4
COPY_HOST:
    LIM FLASH_ADDR/4
    SW zero, addr
    SUB t1, t1                  // 목적지 0x000
    LIM COPY_USER/4
    SUB ra, ra
    ADD ra, addr
    LIM COPY/4
    BNEZ addr, addr

// ---- User Data: Flash 0x200 -> Shared RAM 0x260 ----
.ALIGN 4
COPY_USER:
    LIM FL_USER_DATA_BASE/4
    SUB t0, t0
    ADD t0, addr
    LIM FLASH_ADDR/4
    SW t0, addr
    LIM USER_DATA_BASE/4
    SUB t1, t1
    ADD t1, addr
    LIM START/4
    SUB ra, ra
    ADD ra, addr
    LIM COPY/4
    BNEZ addr, addr

// 복사 루틴: FLASH_ADDR 가 이미지 첫 워드(길이)를 가리킬 때, 길이만큼 t1 부터 복사 후 ra 로
.ALIGN 4
COPY:
    LIM FLASH_DATA/4
    LW t0, addr                 // 길이 N
    LIM COPY_LOOP/4
    BNEZ t0, addr
    BNEZ ra, ra                 // N = 0
.ALIGN 4
COPY_LOOP:
    LIM FLASH_DATA/4
    LW m1, addr
    SW m1, t1
    ADDI t1, 1
    SUB t0, m2
    LIM COPY_LOOP/4
    BNEZ t0, addr
    BNEZ ra, ra

.ALIGN 4
START:
    LIM BOOT_CTRL/4
    SW zero, addr               // BOOT = 0, Host 리셋
    HALT                        // 실행되지 않음
