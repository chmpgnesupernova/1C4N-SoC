// 1C4N Host Firmware (Flash 0x000 → Host SRAM 0x000, 부트로더가 리셋 후 실행)
//
// 동작
//   FRAME 핸들러:   슬롯이 FREE 면 DMA_DST = 슬롯(FILL), 아니면 DMA 버퍼를 비우고 DROP_CNT++
//   DMA 핸들러:     슬롯 READY, frame_id 부여, 클러스터 시작 시도
//   CLUSTER 핸들러: CC_STAT 확인. DONE 이면 CL_READY = 1, TIMEOUT 이면 ERR_CNT++. 슬롯 FREE
//   Main Loop:      CL_READY 면 분류(FC 합 + argmax) 후 결과 큐에 추가, 클러스터 시작 시도,
//                   결과 큐에서 하나 꺼내 GPIO_OUT, 할 일이 없으면 WFI
// 부분 결과 형식: 워커 k 의 0x380 + 16k + c (c = 0-9) = 클래스 c 의 부분 점수 (12-bit 부호).
// 점수 = bias[c] (User Data 0x260 + c) + 네 워커의 부분 점수 합. 점수 차가 ±2047 을 넘지 않아야 한다.
// GPIO_OUT = frame_id[7:0] << 4 | class.  GPIO_IN[11:1] 은 0 이라고 가정(RUN 비트만 사용).
//
// 레지스터 규칙: 핸들러는 addr, ra, m6, m7, m8 만 쓰고 진입/복귀에서 저장·복원한다.
// (CPU 에는 t0-t2 가 없다. 임시 값은 m 레지스터에 둔다.)
.INCLUDE "../map/soc_map.inc"

// 시스템 변수 (System Area 0x2E0-0x2EF)
.EQU SLOT0_ST   0x2E0           // 슬롯 상태
.EQU SLOT_FID   0x2E1           // 슬롯 프레임의 frame_id
.EQU CL_BUSY    0x2E4
.EQU CL_READY   0x2E5
.EQU FRAME_ID   0x2E6           // 다음 frame_id
.EQU RQ_HEAD    0x2E7
.EQU RQ_TAIL    0x2E8
.EQU DROP_CNT   0x2E9
.EQU ERR_CNT    0x2EA
.EQU CUR_FID    0x2EB           // 클러스터가 처리 중인 frame_id
.EQU RQ_BASE    SYS_QUEUE_BASE  // 결과 큐 8칸 x 2워드 (frame_id, class)
.EQU ST_FILL    1
.EQU ST_READY   2
.EQU ST_BUSY    3
.EQU BIAS       USER_DATA_BASE

.ORG 0x000
    LIM INIT/4
    BNEZ addr, addr

// ---- Interrupt 진입 (0x004) ----
.ORG 0x004
ISR:
    ADDI sp, 1
    SW addr, sp
    ADDI sp, 1
    SW ra, sp
    ADDI sp, 1
    SW m6, sp
    ADDI sp, 1
    SW m7, sp
    ADDI sp, 1
    SW m8, sp
    LIM IC_VECTOR/4
    LW ra, addr
    BNEZ ra, ra                 // 핸들러 벡터로
    LIM ISR_EXIT/4              // 벡터 0: 처리할 소스 없음
    BNEZ addr, addr

.ALIGN 4
ISR_EXIT:
    SUB ra, ra
    ADDI ra, 1                  // ra = 1
    LW m8, sp
    SUB sp, ra
    LW m7, sp
    SUB sp, ra
    LW m6, sp
    SUB sp, ra                  // sp -> ra 저장 칸
    SUB sp, ra
    SUB sp, ra                  // sp -> 진입 전 값
    SUB addr, addr
    ADD addr, sp
    ADDI addr, 2
    LW ra, addr                 // ra 복원
    SUB addr, addr
    ADD addr, sp
    ADDI addr, 1
    LW addr, addr               // addr 복원
    RETI

// ---- FRAME: 카메라 프레임 1장이 DMA 버퍼에 참 ----
.ALIGN 4
H_FRAME:
    LIM SLOT0_ST/4
    LW m6, addr
    LIM HF_DROP/4
    BNEZ m6, addr               // 슬롯이 FREE 가 아니면 버림
    LIM FRAME_SLOT_BASE/4
    SUB m7, m7
    ADD m7, addr
    LIM DMA_DST/4
    SW m7, addr                 // 전송 시작
    SUB m6, m6
    ADDI m6, ST_FILL
    LIM SLOT0_ST/4
    SW m6, addr
    LIM HF_END/4
    BNEZ addr, addr
.ALIGN 4
HF_DROP:
    SUB m6, m6
    ADDI m6, 1
    LIM DMA_STAT/4
    SW m6, addr                 // DMA 버퍼 비움
    LIM SLOT0_ST/4
    ADDI addr, DROP_CNT-SLOT0_ST
    LW m7, addr
    ADDI m7, 1
    SW m7, addr
.ALIGN 4
HF_END:
    LIM IC_CLR_FRAME/4
    SW zero, addr
    LIM ISR_EXIT/4
    BNEZ addr, addr

// ---- DMA: Shared RAM 슬롯으로 전송 완료 ----
.ALIGN 4
H_DMA:
    SUB m6, m6
    ADDI m6, ST_READY
    LIM SLOT0_ST/4
    SW m6, addr
    ADDI addr, FRAME_ID-SLOT0_ST
    LW m7, addr                 // m7 = frame_id
    SUB m8, m8
    ADD m8, m7
    ADDI m8, 1
    SW m8, addr                 // FRAME_ID++
    LIM SLOT0_ST/4
    ADDI addr, SLOT_FID-SLOT0_ST
    SW m7, addr
    LIM HD_RET/4
    SUB ra, ra
    ADD ra, addr
    LIM TRY_START/4
    BNEZ addr, addr
.ALIGN 4
HD_RET:
    LIM IC_CLR_DMA/4
    SW zero, addr
    LIM ISR_EXIT/4
    BNEZ addr, addr

// ---- CLUSTER: 프레임 처리 끝 또는 타임아웃 ----
.ALIGN 4
H_CLUSTER:
    LIM CC_STAT/4
    LW m6, addr                 // LOADED=1, BUSY=0: DONE 이면 5, TIMEOUT 이면 9
    SW m6, addr                 // DONE/TIMEOUT 비트 해제 (1 쓰기)
    LIM SLOT0_ST/4
    SW zero, addr               // 슬롯 FREE
    ADDI addr, CL_BUSY-SLOT0_ST
    SW zero, addr               // CL_BUSY = 0
    SUB m7, m7
    ADDI m7, 5
    SUB m7, m6
    LIM HC_TIMEOUT/4
    BNEZ m7, addr
    SUB m7, m7
    ADDI m7, 1
    LIM SLOT0_ST/4
    ADDI addr, CL_READY-SLOT0_ST
    SW m7, addr                 // CL_READY = 1
    LIM HC_END/4
    BNEZ addr, addr
.ALIGN 4
HC_TIMEOUT:
    LIM SLOT0_ST/4
    ADDI addr, ERR_CNT-SLOT0_ST
    LW m7, addr
    ADDI m7, 1
    SW m7, addr
.ALIGN 4
HC_END:
    LIM IC_CLR_CL/4
    SW zero, addr
    LIM ISR_EXIT/4
    BNEZ addr, addr

// ---- 클러스터 시작 시도 (ra 로 복귀, addr m6 m7 만 사용) ----
// 조건: CL_BUSY = 0, CL_READY = 0, 슬롯 READY, RUN = 1
.ALIGN 4
TRY_START:
    LIM CL_BUSY/4
    LW m6, addr
    ADDI addr, 1
    LW m7, addr
    ADD m6, m7
    BNEZ m6, ra                 // 바쁘거나 결과가 아직 남음
    LIM SLOT0_ST/4
    LW m6, addr
    SUB m7, m7
    ADDI m7, ST_READY
    SUB m6, m7
    BNEZ m6, ra                 // READY 슬롯 없음
    LIM GPIO_IN/4
    LW m6, addr
    SUB m7, m7
    ADDI m7, 1
    SUB m7, m6
    BNEZ m7, ra                 // RUN = 0
    LIM FRAME_SLOT_BASE/4
    SUB m6, m6
    ADD m6, addr
    LIM CC_FRAME/4
    SW m6, addr
    LIM SLOT0_ST/4
    ADDI addr, SLOT_FID-SLOT0_ST
    LW m6, addr
    ADDI addr, CUR_FID-SLOT_FID
    SW m6, addr
    LIM CC_START/4
    SW m6, addr                 // SCATTER 시작
    SUB m7, m7
    ADDI m7, ST_BUSY
    LIM SLOT0_ST/4
    SW m7, addr
    SUB m7, m7
    ADDI m7, 1
    ADDI addr, CL_BUSY-SLOT0_ST
    SW m7, addr                 // CL_BUSY = 1
    BNEZ ra, ra

// ---- 초기화 ----
.ALIGN 4
INIT:
    LIM 0x7F
    SUB sp, sp
    ADD sp, addr
    ADDI sp, 3                  // sp = 0x1FF (스택은 0x200 부터 위로)
    SUB m7, m7
    ADDI m7, 1                  // m7 = 1
    LIM SYS_VARS_BASE/4
    SUB m8, m8
    ADD m8, addr
    SUB m6, m6
    ADDI m6, 15
    ADDI m6, 1                  // 16
.ALIGN 4
INIT_CLR:                       // 시스템 변수 0 으로
    SW zero, m8
    ADDI m8, 1
    SUB m6, m7
    LIM INIT_CLR/4
    BNEZ m6, addr
    LIM 0xFF
    ADDI addr, 4
    SUB m6, m6
    ADD m6, addr                // m6 = 0x400 (Worker Firmware Flash 주소)
    LIM CC_PROG/4
    SW m6, addr
.ALIGN 4
WAIT_LOAD:
    LIM CC_STAT/4
    LW m6, addr
    SUB m6, m7                  // LOADED=1, BUSY=0 이면 0
    LIM WAIT_LOAD/4
    BNEZ m6, addr
    SUB m6, m6
    ADDI m6, 7
    LIM IC_ENABLE/4
    SW m6, addr
    EI

// ---- Main Loop ----
.ALIGN 4
MAIN:
    DI
    LIM SLOT0_ST/4
    ADDI addr, CL_READY-SLOT0_ST
    LW m6, addr
    LIM DO_FC/4
    BNEZ m6, addr
    LIM M_RET/4
    SUB ra, ra
    ADD ra, addr
    LIM TRY_START/4
    BNEZ addr, addr
.ALIGN 4
M_RET:
    LIM SLOT0_ST/4
    ADDI addr, RQ_HEAD-SLOT0_ST
    LW m6, addr
    ADDI addr, 1
    LW m7, addr
    SUB m7, m6                  // tail - head
    LIM DO_OUT/4
    BNEZ m7, addr
    WFI                         // IE = 0: 대기만 하고, 아래 EI 에서 진입
    EI
    LIM MAIN/4
    BNEZ addr, addr

// 결과 큐에서 하나 꺼내 GPIO_OUT (DI 상태로 들어옴, m6 = head)
.ALIGN 4
DO_OUT:
    LIM RQ_BASE/4
    ADD addr, m6
    ADD addr, m6                // RQ_BASE + 2*head
    LW m7, addr                 // frame_id
    ADDI addr, 1
    LW m8, addr                 // class
    ADD m7, m7
    ADD m7, m7
    ADD m7, m7
    ADD m7, m7                  // frame_id << 4 (하위 8비트만 남음)
    ADD m7, m8
    LIM GPIO_OUT/4
    SW m7, addr
    ADDI m6, 1                  // head = (head + 1) mod 8
    SUB m8, m8
    ADD m8, m6
    SUB m7, m7
    ADDI m7, 8
    SUB m8, m7
    LIM DO_OUT_W/4
    BNEZ m8, addr
    SUB m6, m6
.ALIGN 4
DO_OUT_W:
    LIM SLOT0_ST/4
    ADDI addr, RQ_HEAD-SLOT0_ST
    SW m6, addr
    EI
    LIM MAIN/4
    BNEZ addr, addr

// 분류: 점수 = bias + 네 부분 점수, 최대 클래스 (같으면 낮은 번호)
// m1 점수, m2 부분 점수 주소, m3 읽은 값, m4 부호와 루프 검사, m5 최고 점수, m6 최고 클래스,
// m7 현재 클래스, m8 첫 클래스 표시, ra bias 주소 (서브루틴 호출이 없으므로 ra 를 쓴다)
.ALIGN 4
DO_FC:
    EI
    LIM BIAS/4
    SUB ra, ra
    ADD ra, addr
    SUB m8, m8
    ADDI m8, 1
    SUB m7, m7
.ALIGN 4
FC_LOOP:
    LW m1, ra                   // bias[c]
    LIM PARTIAL_BASE/4
    SUB m2, m2
    ADD m2, addr
    ADD m2, m7                  // 0x380 + c
    LIM 4                       // addr = 16 (워커 간격)
    LW m3, m2
    ADD m1, m3
    ADD m2, addr
    LW m3, m2
    ADD m1, m3
    ADD m2, addr
    LW m3, m2
    ADD m1, m3
    ADD m2, addr
    LW m3, m2
    ADD m1, m3
    LIM FC_TAKE/4
    BNEZ m8, addr               // 첫 클래스는 그대로 최고
    SUB m4, m4
    ADD m4, m1
    SUB m4, m5                  // d = 점수 - 최고
    LIM FC_SIGN/4
    BNEZ m4, addr               // d != 0 이면 부호 검사
    LIM FC_NEXT/4
    BNEZ addr, addr             // 같으면 낮은 번호 유지
.ALIGN 4
FC_SIGN:
    // d != 0: 부호 비트를 11번 시프트해 0(양수) 또는 -1(음수)
    SRAI m4
    SRAI m4
    SRAI m4
    SRAI m4
    SRAI m4
    SRAI m4
    SRAI m4
    SRAI m4
    SRAI m4
    SRAI m4
    SRAI m4
    LIM FC_NEXT/4
    BNEZ m4, addr               // 음수면 다음 클래스
.ALIGN 4
FC_TAKE:
    SUB m5, m5
    ADD m5, m1
    SUB m6, m6
    ADD m6, m7
    SUB m8, m8
.ALIGN 4
FC_NEXT:
    ADDI ra, 1
    ADDI m7, 1
    SUB m4, m4
    ADD m4, m7
    LIM 2
    ADDI addr, 2                // addr = 10
    SUB m4, addr                // 클래스 10개를 다 봤으면 0
    LIM FC_LOOP/4
    BNEZ m4, addr
    // 결과 큐에 (CUR_FID, class) 추가
    LIM SLOT0_ST/4
    ADDI addr, CUR_FID-SLOT0_ST
    LW m1, addr                 // frame_id
    LIM SLOT0_ST/4
    ADDI addr, RQ_HEAD-SLOT0_ST
    LW m2, addr                 // head
    ADDI addr, 1
    LW m3, addr                 // tail
    LIM RQ_BASE/4
    ADD addr, m3
    ADD addr, m3
    SW m1, addr
    ADDI addr, 1
    SW m6, addr
    ADDI m3, 1                  // tail = (tail + 1) mod 8
    SUB m4, m4
    ADD m4, m3
    SUB m5, m5
    ADDI m5, 8
    SUB m4, m5
    LIM FC_T1/4
    BNEZ m4, addr
    SUB m3, m3
.ALIGN 4
FC_T1:
    SUB m4, m4
    ADD m4, m3
    SUB m4, m2                  // 새 tail == head 이면 가득 참: 가장 오래된 것 버림
    LIM FC_T2/4
    BNEZ m4, addr
    ADDI m2, 1
    SUB m4, m4
    ADD m4, m2
    SUB m4, m5
    LIM FC_T3/4
    BNEZ m4, addr
    SUB m2, m2
.ALIGN 4
FC_T3:
    LIM SLOT0_ST/4
    ADDI addr, RQ_HEAD-SLOT0_ST
    SW m2, addr
.ALIGN 4
FC_T2:
    LIM SLOT0_ST/4
    ADDI addr, RQ_TAIL-SLOT0_ST
    SW m3, addr
    LIM SLOT0_ST/4
    ADDI addr, CL_READY-SLOT0_ST
    SW zero, addr               // CL_READY = 0: 다음 프레임 시작 가능
    LIM MAIN/4
    BNEZ addr, addr

// ---- 벡터 테이블 ----
.ORG 0x1F0
    LIM H_FRAME/4
    BNEZ addr, addr
.ORG 0x1F4
    LIM H_DMA/4
    BNEZ addr, addr
.ORG 0x1F8
    LIM H_CLUSTER/4
    BNEZ addr, addr
