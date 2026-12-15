# CLAUDE.md

개발용 기록. 보고서에는 넣지 않지만 개발에 필요한 상세 명세, 결정 사항, 문제와 해결 방법을 모은다. 새로 알게 된 것은 해당 절에 바로 추가한다.

기준 문서는 팀 설계 문서 "디지털회로설계및언어 project 3, Team 1"(이하 명세서)이다. 명세서와 이 파일이 다르면 아래 "결정 사항"이 우선이고, 명세서 수정이 필요한 항목은 "명세서 수정 필요"에 적는다.

## 1. 결정 사항

- 합성, P&R 은 CPU 칩(chip/)만 한다. 컨트롤러 5개(System Bus Controller, Interrupt Controller, Video DMA, Cluster Controller, GPIO Controller)와 host_block, worker_node 래퍼는 합성 가능한 RTL 로 쓰되 합성하지 않는다. 메모리(Host SRAM, Shared RAM, Flash, Local SRAM, Boot ROM)는 behavioral 모델.
- 기능 검증은 RTL 시뮬레이션(UVM + Verilator). CPU 만 합성 넷리스트, SDF gate-level 시뮬레이션을 추가로 한다.
- 합성은 SystemVerilog 소스가 완성된 뒤에 시도한다.
- Interrupt 는 명령어 경계(`instr_en` 클럭)에서만 받는다. LW, MAT 등 여러 클럭 명령어 도중에는 받지 않는다. Next PC 는 PC 레지스터 값 그대로. WFI 중 irq = 1, IE = 1 이면 ira 는 WFI 다음 주소.
- MMULSW 곱셈 클럭(phase 0, 1)에는 `sram_addr` 에 PC 를 내보낸다. 현재 RTL 은 MAC 중간값이 주소로 나가서 FLASH_DATA(0x3C8) 읽기 부작용, DMA/CC 불필요 대기를 일으킬 수 있다.
- `inout_sw` 핀을 없애고 `irq` 입력 핀을 둔다(신호 26개 유지). 패드 OE 와 보드 버스 방향은 `memwrite` 로 정한다. 현재 칩은 MMULSW 곱셈 클럭에도 `inout_sw = 1` 이므로 그대로 OE 로 쓰면 안 된다.
- Boot ROM 은 Host 블록(보드) 안에 있고 CPU 칩 안이 아니다. 시스템 버스와 연결되지 않으므로 System Bus Controller 에서 다루지 않는다. 0x000-0x1FF 접근은 host_block 의 로컬 디코더가 처리하고, 0x200 이상만 sys_bus_ctrl 로 나간다. BOOT 신호, 호스트 리셋 펄스, BOOT = 0 일 때 0x000-0x1FF 쓰기의 BUS_ERR 은 sys_bus_ctrl ↔ host_block 사이드밴드 선으로 둔다. IC 는 host_block 안에 두되 레지스터는 sys_bus_ctrl 의 레지스터 버스(reg_if)로 접근.
- 보드 수준에서는 양방향 버스를 쓰지 않는다. `top_cpu_synth` 의 분리 포트(`data_in`, `data_out`, `memwrite`)를 직접 연결하고 방향은 mux 로 푼다. `cpu_padded.v`, `Buffer_InOut.sv`(TBUFX1)는 칩 단위 gate-level 흐름에서만 쓴다. Verilator 의 tristate 지원이 제한적이기 때문.
- 메모리 맵 원본은 `sw/map/soc_map.yaml` 하나. `soc_pkg.sv`, `soc_map.inc`, UVM 상수는 생성한다.
- 펌웨어는 어셈블리로 직접 작성한다(컴파일러 없음). `asm.py` 는 기존 `chip/tools/assembler.py` 확장.
- CNN 어플리케이션: 32×32 binary 이미지 숫자 인식. 1워드(12-bit)에 8픽셀, 프레임 1장 = 1,024픽셀 = 128워드.
- 문서와 코드에서 "Worker 커널" 이라는 표현을 쓰지 않는다. Worker Firmware 로 쓴다.
- 하드웨어는 동작할 소프트웨어를 의식하되 소프트웨어(CNN)에 맞춰 바꾸지 않는다. CNN 은 어플리케이션이므로 하드웨어 제약 안에서 Claude 가 정한다.
- 카메라는 이진 픽셀 8개를 묶어 `cam_data[7:0]` 로 보낸다. 프레임 1장 = 128번 전송 = 128워드. DMA 는 묶지 않고 그대로 복사한다.
- 픽셀 워드 형식: 데이터는 `[7:0]`, `[11:8]` = 0. CPU 는 워드 주소 방식이라 바이트 endian 이 정해져 있지 않으므로 Big Endian 으로 한다: bit 7 = 가장 왼쪽 픽셀, bit 0 = 오른쪽. 행 우선, 1행 = 4워드, 낮은 주소가 왼쪽. 워드 i → 행 i/4, 열 8×(i%4) + (7 − bit).
- 카메라 10 FPS 가정 (프레임 간격 100 ms, 65 ns 클럭 기준 약 1.5M 클럭).
- 픽셀 풀기는 방안 A: Cluster Controller 는 묶인 상태 그대로 넘기고, Worker Firmware 가 각자 푼다.
- 프레임 슬롯 1개(128워드). DMA 내부 버퍼가 1장을 들고 있으므로 실질 2단 큐.
- Shared RAM 배치 (합계 448워드, 기존 슬롯 64 × 2 를 128 × 1 로 바꾼 것 외 동일):
  `0x380-0x3BF` 부분 결과 64 (워커 4 × 16), `0x300-0x37F` 프레임 슬롯 128, `0x2F0-0x2FF` System 큐 16, `0x2E0-0x2EF` System 변수 16, `0x260-0x2DF` User Data 128, `0x200-0x25F` 스택 96.
- Worker Firmware 이미지(Flash 0x400~): 첫 워드 = 길이 N, 다음 N워드를 Local SRAM 0x000 부터 복사(부트로더와 같은 형식). 가중치는 Worker Firmware 이미지 안에 포함(Local SRAM 0x200~).
- DMA 내부 버퍼 128워드. 3.4.4 범위 검사는 DMA_DST 부터 128워드 기준.
- SCATTER 는 broadcast: 프레임 128워드를 워커 4개 Local SRAM 0x300-0x37F 에 동시에 쓴다(LOAD 와 같은 방식). 하드웨어는 타일 구조를 모르고, 담당 영역은 Worker Firmware 가 tile_id 로 고른다. 명세서 3.5.4, 표 24 는 이 방식으로 고쳐야 한다.
- TIMEOUT 은 CNN 이 아닌 프레임 간격 기준: RUN 상태 65,536클럭(65 ns 기준 약 4.3 ms, 10 FPS 프레임 간격의 약 4%). 명세서 3.5.5 의 4,096 을 고쳐야 한다.
- CNN 어플리케이션: 32×32 흑백 binary 손글씨 숫자 판별. 구조는 하드웨어 제약(9절) 안에서 학습 실험으로 정한다.
- (dev_banked) 합성 면적 70% 를 맞추려고 레지스터 파일을 줄인다: t0-t2 삭제(x13-x15 읽기 0, 쓰기 무시), ira 는 9비트 전용(인터럽트 진입만 쓰고 RETI 만 읽음, 일반 읽기 0, 일반 쓰기 무시), ra 와 sp 는 10비트(읽으면 위 2비트 0). 물리 레지스터 12개. bank 비트는 추가하지 않는다(행렬 확장용 bank 도 검토 후 기각: 물리 레지스터를 늘리면 면적 목표와 반대, 늘리지 않으면 이름만 바뀜).

## 2. 미정 사항


## 3. 명세서 수정 필요

2026-12-11: 레지스터 12개(dev_banked, main 머지) 내용을 명세서에 반영함. 2.2.1 표 4(t0-t2 행 삭제, 13-15번 미구현, ra/sp 10비트, ira 9비트 전용), 2.2.3, 2.3.8, 4.1.1 부트로더 예시(t0/t1 → m5/m6), 5장 수치(프레임 30,888, Worker 28,924-29,638, 표 31-33).

2026-12-07: 아래 항목을 Google Docs 명세서(DDL prj 3, 1-4장)에 반영함. 표 7 funct, 표 28/29(시스템 변수, 슬롯 1개), Main Loop 순서, 3.2.2 사이드밴드 설명 포함. 표 24 가 빠져 있어 GPIO 표부터 번호를 하나씩 당김(GPIO = 표 24, 시스템 변수 = 표 28). 5-7장은 아직 문서에 없음.

32×32, 1워드 8픽셀로 바뀌면서 8×8 기준인 곳 (쪽수는 PDF 기준):

| 쪽 | 위치 | 현재 내용 |
| --- | --- | --- |
| 18 | 3.4 첫 단락 | 프레임 8 × 8, 픽셀 1개 = 1워드 |
| 19 | 표 21 | `cam_data` 8-bit "픽셀 값" |
| 19 | 3.4.3 1번, 4번 | 픽셀 64개, 64워드 전송 |
| 19 | 3.4.4 | DMA_DST 부터 64워드 범위 검사 |
| 21 | 3.5.4, 표 24 | 8 × 8 입력, 3 × 3 합성곱, 6 × 6 출력, 5 × 5 타일, 2픽셀 겹침 → broadcast 로 교체 |
| 21 | 3.5.5 | TIMEOUT 4,096클럭 → 65,536 |
| 24 | 표 28 | 프레임 슬롯 2개 각 64워드, 부분 결과 4 × 16 |
| 15 | 표 14 | Worker 입력 0x300-0x37F, 출력 0x380-0x3EF |
| 21 | 표 23 GATHER | 0x380 부터 16워드 |
| 26 | 4.2.5 | 0x380 + 16k 부터 16워드 |

위 항목은 1절 결정(카메라 묶음 전송, 128워드 프레임, 슬롯 1개, 방안 A)에 맞춰 명세서를 고쳐야 한다. 표 21 `cam_data` 설명은 "8픽셀 묶음, bit 7 = 왼쪽".

그 외:
- 4.1.1 7번(BOOT_CTRL 에 0 쓰면 호스트 리셋)이 16쪽 메모("필요 없는 문구")로 지운 3.2.2 문단에 의존한다. 동작은 사이드밴드로 유지하되 설명 위치를 옮겨야 한다.
- 표 22 CC_PROG 설명의 "Worker 커널" → Worker Firmware.

## 4. 기존 칩 (chip/, 8조 인수인계) 상세

출처: `chip/README_HANDOVER.md`, `chip/ISA_Specification_v1_5.md`, RTL 직접 확인.

- ETRI 500 nm, 1 mm × 1 mm, 패드 28개, 최종 클럭 65 ns. Setup +1.303 ns, Hold +1.174 ns, DRC 0, LVS CORRECT.
- 레지스터 `x0`-`x10` 만 구현(`REGFILE_banked.sv` 의 `rf [1:10]`). x11-x15 읽기는 X. 리셋 초기화 없음.
- 디코더가 `is_mat = op[3:2] == 2'b10` 이라 opcode 1001-1011 이 MAT 로 처리된다. opcode 9 추가 시 고쳐야 함.
- 파이프라인 없음. `instr_en` 클럭에 인출하고 `PC ← sram_addr + 1`. BNEZ 분기 시 그 클럭에 `sram_addr` = 목적지로 바로 인출.
- 메모리 읽기는 같은 클럭 안(비동기). 쓰기는 `memwrite = 1` 상승 에지.
- 명령어별 클럭 수 (인출 클럭 포함, RTL-ISS 비교로 확인): ADD/SUB/ADDI/SRAI/LIM/BNEZ/RETI/EI/DI 1, LW 2, SW 3, MADD/MSUB 4, MLWX 5, MSWX 6, MMULSW 13, WFI 1 + 대기.
- MMULSW: 원소마다 phase 0, 1 곱(MAC), phase 2 저장, 마지막 원소 phase 3 인출. 곱셈 phase 에 `Addrsrc = 1` 이라 `sram_addr` = ALU_value(MAC 중간값) — 1절 결정으로 수정.
- `inout_sw` 는 레지스터 출력. MMULSW 동안 `~mul_high` 이면 1.
- RTL 이 ETRI 셀을 직접 인스턴스한다(ADDER: FAX1, MUL: HAX1/FAX1/XNOR2X1/OR2X1, Buffer_InOut: INVX1/TBUFX1). 시뮬레이션에 `chip/pnrSrc/etri050_std.v` 필요(specify 블록 포함, Verilator 는 무시하며 경고).
- `top_pkg.sv` 의 ADDI 주석은 "-8 ~ +7" 로 남아 있으나 RTL 은 0-15 zero-extend.

알려진 문제:
- `tools/program_verify.py` 282행 ADDI 가 8-15 를 음수로 계산. `imm4 = rs` 로 고쳐야 칩과 같다. 어셈블러도 음수 즉치를 받아 `ADDI x9, -1` 이 +15 가 된다.
- `run_light_sensor_cases.sh rtl` 은 없는 `filelist/top_cpu_synth.f` 를 읽어 실패.
- tb 클럭 불일치: check/check_syn 55 ns, fc4x4 60 ns, nitro/fc8x8 65 ns. 칩 기준은 65 ns.
- `filelist/top_cpu.f`, `syn_top_cpu.f` 첫 줄은 `./prm/...` 셀 모델 경로(학교 서버 PDK 링크 필요). `nitro_top_cpu.f`, `fc8x8/run.sh` 는 `pnrSrc/` 모델 사용.
- 기존 스크립트는 전부 Questa(vlog/vsim)용. Verilator, UVM 스크립트 없음.
- 기존 어셈블러: `x0`-`x15` 이름만, 라벨, 수식, `.EQU`, `.INCLUDE` 없음. 명세서 예제(`LIM COPY/4` 등)를 어셈블할 수 없다.

## 4.1 수정한 CPU (prj3)

- SYS(opcode 9) funct `[7:4]`: RETI 0000, EI 0001, DI 0010, WFI 0011. `[3:0]` = 0000. 명세서에 funct 값이 없어서 정한 것 — 명세서 표 7 에 추가 필요. 그 외 funct 는 1클럭 NOP.
- opcode 1010-1111 은 모두 HALT 처럼 정지(`instr_en` = 0). MAT funct 011 은 1클럭 NOP, MAT bit 7 은 무시.
- Interrupt 진입 조건: 인출 클럭(`instr_en`)에 `irq & IE_eff`. `IE_eff = EI | RETI | (IE & ~DI)` — DI 는 자기 경계에서 이미 막고, EI/RETI 는 자기 경계부터 받는다(RETI 경계에서 다시 진입하면 ira 는 RETI 목적지). 진입: `ira ← 원래 인출 주소`, `IE ← 0`, 0x004 인출. 추가 클럭 없음.
- ira(x11) 는 레지스터 파일 안에 두고 진입용 쓰기 포트를 하나 더 둠. 같은 클럭에 일반 쓰기와 겹치면 진입 쓰기가 이긴다.
- BNEZ, RETI 목적지는 9비트(`Rs[8:0]`). 기존 RTL 은 `Rs[9:0]` 로 인출해서 bit 9 가 1 이면 데이터 영역을 인출했다 — 수정.
- MMULSW 곱 phase 에 `Addrsrc = 0` (주소 = PC). tb 가 이 클럭에 데이터 주소가 나오면 실패 처리.
- `inout_sw` 는 CPU_CONTROL 내부 레지스터로만 남음(SW, MSWX 쓰기 시점). 포트 제거, `irq` 포트 추가.
- 주의: SW/MSWX 의 첫 클럭(counter 0)에는 쓰기 주소가 `memwrite = 0` 으로 먼저 버스에 나온다. 보드는 이 클럭을 읽기와 구분할 수 없으므로 FLASH_DATA(읽기 부작용)에 SW 하지 말 것. 다른 레지스터는 읽기 부작용이 없어 무해.
- dev_banked: 레지스터 파일 축소(1절). Oasys 결과(15개 842,342 µm² 81.6%, 12개 731,290 µm² 70.8%, 한도 722,579 µm²) 기준으로 ira 3비트와 ra/sp 4비트를 더 줄여 약 67-69% 를 예상. 15개일 때 합성 최악 경로 끝점이 ira 쓰기 mux(`rf_reg[11][11]/D`)였는데, ira 전용화로 이 경로가 없어진다.
- 합성 위험(이전): 레지스터 10개 → 15개. 기존 합성에서 레지스터 파일이 633,370 µm² 중 361,958 µm². 단순 비례면 약 +180,000 µm² 로 1 mm × 1 mm(패드 포함)에 맞는지 합성 단계에서 확인 필요.
- 게이트 수준 tb(`tb_top_cpu_check_syn.sv`, `tb_top_cpu_check_nitro.sv`)와 filelist 는 아직 `inout_sw` 를 쓴다. 합성 단계에서 다시 만든다. `top_if.sv`, `SRAM.sv`, `tb_top_cpu.sv`, `cpu_padded.v` 는 새 포트로 고침.

## 4.2 CPU 테스트

- `verif/cpu/run_cpu_tests.py`: directed(`verif/cpu/tests/*.s`, `.irq`) + 랜덤 300개(`gen_random.py`). 어셈블 → ISS 결과와 RTL(`chip/tb/tb_top_cpu_check.sv`, Verilator) 결과를 글자 그대로 비교: 메모리 쓰기(클럭, 주소, 값), 최종 레지스터, HALT 클럭.
- 클럭 번호: 리셋 해제 후 첫 클럭이 0, 첫 명령어는 클럭 1 시작. tb 는 negedge 에 irq 를 바꾸고 상태를 기록한다.
- 랜덤 프로그램: 앞쪽 분기만, 쓰기는 데이터 영역만, ISR 은 `ADDI m8, 1; RETI`. x13, x14, x15, ira 도 읽기/쓰기 대상에 넣어 "읽으면 0, 쓰기 무시" 를 확인한다. `t_regs.s` 는 ra/sp 10비트 잘림과 미구현 레지스터를 확인한다. 코드가 0x1C0 을 넘으면 데이터와 겹쳐 어셈블 오류가 나므로 길이 30-75 단위로 제한.

## 5. 레지스터 번호

| 번호 | 이름 | 비고 |
| --- | --- | --- |
| 0 | zero | 항상 0 |
| 1-4 | m1-m4 | X1 (행 우선 00, 01, 10, 11) |
| 5-8 | m5-m8 | X2 |
| 9 | ra | dev_banked: 10비트 |
| 10 | addr | LIM 목적지 (기존 x10 과 같음) |
| 11 | ira | Interrupt 복귀 주소, 9비트 전용. 일반 읽기 0, 일반 쓰기 무시 |
| 12 | sp | 마지막 항목을 가리킴, 위로 쌓음. dev_banked: 10비트 |
| 13-15 | (없음) | dev_banked: 미구현, 읽기 0, 쓰기 무시. 이전 t0-t2 |

## 6. 펌웨어 개발 메모

- 하드웨어와 펌웨어 사이 약속(ISA, 메모리 맵, 레지스터 비트 의미, 쓰기 1 해제 비트, 읽기 부작용 레지스터 FLASH_DATA)을 먼저 고정하면 펌웨어는 ISS 에서 독립 개발 가능.
- Worker Firmware 는 Local SRAM 만 쓰므로 거의 완전히 독립. 부트로더는 Flash 레지스터와 BOOT_CTRL 모델만 필요. Host Firmware 는 ISS 에 주변장치 Python 모델이 필요.
- ISS 클럭 수를 RTL 과 똑같이 맞춘다(4절). RUN 65,536클럭 TIMEOUT, 프레임 처리율(OVF, DROP) 예측에 쓴다.
- RTL 통합으로만 확인되는 것: Interrupt 도착 시점, 중재 대기, Main Loop DI/EI 구간 경쟁 상태, Worker 실제 실행 시간.

## 7. 검증 메모

- 오류 시나리오: OVF(cam_agent 빠른 프레임), 슬롯 없음/DROP(RUN = 0 상태 연속 프레임), TIMEOUT(`sw/tests/worker_timeout.s`), DMA ERR/BUS_ERR(`sw/tests/host_bad_addr.s`), POST 실패(`sram_async.sv` stuck-bit 주입 hook).
- 기준 모델: `sw/app/golden.py`(Python) 기준, scoreboard 의 `soc_ref_model.sv` 가 같은 계산. 고정 프레임으로 두 모델 일치 확인.
- Verilator 의 UVM 지원 범위는 버전마다 다르다. 서버 Verilator 버전 확인 필요.

## 8. 작업 환경

- 클라우드 작업 공간에는 Verilator 가 없어서 시뮬레이션은 GitHub Actions(`.github/workflows/ci.yml`, ubuntu-24.04, Verilator 5.020)에서 돌린다. 단계는 `scripts/ci_steps.sh` 에 추가. push 후 `bash scripts/ci_wait.sh` 로 결과와 로그를 본다(전체 sha 필요, 스크립트가 처리). artifact 다운로드는 프록시가 막으므로 로그만 쓴다.
- Python 도구(asm, iss, gen_map)는 작업 공간에서 바로 돌릴 수 있다. `python3 verif/cpu/run_cpu_tests.py --iss-only` 로 ISS 쪽만 먼저 확인.
- 브랜치: 개발은 `dev` 에서 하고, 단계마다 사용자가 `main` 으로 머지한다. 작업 시작 전 `origin/main` 변경(사용자가 main 에서 직접 고친 README 등)을 `dev` 에 머지해 둔다.
- shallow clone 의 fetch refspec 이 main 만 가리켜서 `origin/dev` 가 안 생긴 적이 있다. `git config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'` 로 해결.
- PR 생성: `gh pr create` 는 GraphQL 이 막혀 실패한다. `gh api repos/chmpgnesupernova/1c4n-soc/pulls -f title=... -f head=... -f base=main -f body=...` 사용.
- push: `git -c push.negotiate=true push` (shallow clone).

## 9. CNN 설계 제약 (어플리케이션 단계에서 사용)

- 연산: MMULSW 는 하위 6비트(−32-31) 부호 곱, 12비트 누산, 포화 없음. 입력이 binary 라 합성곱은 "픽셀 1 위치의 가중치 합" 으로 곱셈 없이 계산 가능.
- 픽셀 풀기: ISA 에 AND, 왼쪽 시프트가 없다. `ADD Rd, Rd` 로 2배, SRAI 로 ½. 비트 테스트 방법(부호 비트로 밀어 올리기, nibble 표 조회 등)은 Worker Firmware 작성 때 클럭 수로 비교.
- Worker Local SRAM: 명령어 0x000-0x1FF(512), 가중치 0x200-0x2FF(256), 입력 0x300-0x37F(128), 출력 0x380-0x3EF(112, GATHER 는 앞 16워드), 인자 0x3F0-0x3FE, DONE 0x3FF. 4개 워커가 같은 이미지를 받으므로 워커별로 다른 가중치가 필요하면 모두 한 이미지에 넣고 tile_id 로 고른다.
- Host: FC 가중치는 Shared RAM User Data(128워드). 부분 결과는 워커당 16워드.
- 후보 구조(학습 실험 전 출발점): 3×3 합성곱 필터 몇 개 + ReLU + 사분면 pooling → 워커가 FC 일부까지 계산해 클래스 10개 부분 점수를 내고(16워드 안), Host 는 4개 합 + bias 후 argmax. 이렇게 하면 FC 가중치가 Worker 이미지에 들어가 Host User Data 부담이 줄어든다.
- 시간 예산: 프레임 간격 약 1.5M 클럭. Worker 실행 시간은 TIMEOUT 값(2절) 안이어야 한다.

## 10. 보드 모듈 명세 (구현 기준)

공통: 클럭 하나(`clk`), 보드 리셋 `rst_n`(동기, active low). 레지스터 접근은 Host 의 한 클럭(쓰기는 `we = 1` 인 상승 에지). 읽기 데이터는 같은 클럭 조합 출력.

레지스터 버스: sys_bus_ctrl 이 0x3C0-0x3FF 접근을 모든 장치에 같은 신호(`reg_addr[9:0]`, `reg_we`, `reg_wdata`)로 뿌리고, 각 장치는 자기 주소만 디코드해 `reg_rdata`(아니면 0)를 낸다. sys_bus_ctrl 이 OR 해서 Host 에 돌려준다.

메모리 클라이언트 포트(DMA, CC): `req`, `addr`, `we`, `wdata` 를 grant 까지 유지. `gnt` 는 조합 출력이며 grant 클럭에 읽기 데이터가 유효하고 쓰기는 그 상승 에지에 일어난다. 중재(shared_arb): Host 접근 클럭에는 grant 없음, 두 클라이언트가 동시에 요청하면 직전 grant 를 받지 않은 쪽. Flash 도 같은 모듈로 Host(FLASH_DATA 읽기)와 CC 를 중재.

- host_block: Host CPU + Host SRAM(512) + Boot ROM(512) + IC. 주소 < 0x200: 읽기는 BOOT ? Boot ROM : Host SRAM, 쓰기는 BOOT ? Host SRAM : 무시 + `bus_err_set`. 주소 ≥ 0x200 은 sys_bus_ctrl 로. CPU 리셋 = `rst_n & ~host_rst`.
- sys_bus_ctrl: BOOT_CTRL(BOOT 리셋 1, 0 쓰면 1→0 일 때만 `host_rst` 한 클럭; 1 쓰기는 무시, BOOT 는 보드 리셋으로만 1. BUS_ERR 은 `bus_err_set` 으로 1, 1 쓰면 해제), FLASH_ADDR(12-bit), FLASH_DATA(읽으면 flash[FLASH_ADDR], 그 상승 에지에 FLASH_ADDR+1). 0x200-0x3BF → Shared RAM, 0x3C0-0x3FF → 레지스터. 없는 레지스터는 0, 쓰기 무시.
- intc: 소스 펄스 `evt[2:0]`(FRAME, DMA, CLUSTER) → pending. IC_CLR_* 쓰기로 해제, 같은 클럭에 이벤트가 오면 이벤트 우선. `irq = |(pending & enable)`, IC_VECTOR = 허용된 대기 중 번호 최소의 벡터, 없으면 0.
- gpio: GPIO_OUT R/W(리셋 0) → `gpio_out[11:0]`. GPIO_IN = `gpio_in` 2단 동기화.
- video_dma: `cam_vsync` 펄스로 프레임 시작(포인터 0). FULL 이면 그 프레임은 버리고 OVF = 1. `cam_valid` 마다 버퍼[ptr] = cam_data, 128개가 차면 FULL = 1, FRAME 이벤트. vsync 가 128개 전에 다시 오면 처음부터. DMA_DST 쓰기: FULL & ~BUSY 일 때만 — 범위(0x200 ≤ dst, dst + 128 ≤ 0x3C0) 밖이면 ERR = 1 로 끝, 안이면 BUSY = 1 로 128워드 전송 후 FULL = 0, BUSY = 0, DMA 이벤트. 그 외 상태에서 DMA_DST 쓰기는 무시. DMA_STAT 쓰기: bit0 = 1 이면(~BUSY 일 때) 버퍼 비움, bit2/bit3 = 1 이면 OVF/ERR 해제.
- cluster_ctrl: CC_PROG 쓰기(~BUSY) → LOAD: flash[prog] = N, flash[prog+1..prog+N] 를 Local SRAM 0..N-1 에 4개 동시에. 끝나면 LOADED = 1(LOAD 시작 때 0). CC_FRAME 은 슬롯 주소 저장. CC_START 쓰기(~BUSY & LOADED, 아니면 무시) → frame_id 저장, DONE/TIMEOUT 자동 해제, SCATTER: shared[frame..+127] → 4개 Local 0x300.., 이어서 워커 k 에 0x3F0 = k, 0x3F1 = frame_id, 0x3FF = 0. RUN: 워커 리셋 해제, 워커 버스의 0x3FF 쓰기를 DONE 으로 기록, 4개 모두면 GATHER, 65,536클럭 넘으면 워커 리셋 + TIMEOUT = 1 + CLUSTER 이벤트(부분 결과 안 씀). GATHER: 워커 리셋, Local[k] 0x380+j → shared 0x380 + 16k + j (j = 0-15). 끝나면 DONE = 1, CLUSTER 이벤트. CC_STAT: LOADED, BUSY(IDLE 이 아님), DONE, TIMEOUT. DONE/TIMEOUT 은 1 쓰면 해제.
- worker_node: CPU + Local SRAM(1024). `wrst_n = 0` 이면 Local SRAM 포트는 CC, 1 이면 CPU. CPU irq = 0. `done_wr` = CPU 가 0x3FF 에 쓰는 클럭.

## 11. 테스트 작성 중 겪은 문제

- tb 의 `check(input bit cond)` 에 `stat() & 4'b0010` 같은 다비트 값을 넘기면 LSB 만 남아 항상 0 이 된다. `!= 0` 으로 비교해서 넘길 것.
- SV function 안에는 `#1` 같은 지연을 쓸 수 없다. 조합 출력을 읽는 함수는 주소를 미리 고정해 두거나 task 로.
- 레지스터 쓰기 task 가 끝난 직후 같은 시각에 조합 읽기 결과를 보면 이전 값이 보인다. 쓰기 task 끝에 `#1`.
- 한 클럭 이벤트 펄스(evt_*)는 BUSY 가 내려가는 에지에 세워지고 다음 에지에야 셀 수 있다. 대기 루프 뒤에 한 클럭 더 기다린 다음 검사.
- `LIM 0` 이면 addr = 0 이라 `BNEZ addr, addr` 는 분기하지 않는다. 0x000 에 둔 루프의 무조건 분기에 쓰면 빠져나간다 — 루프는 0 이 아닌 주소에 둘 것. (tb_cc 의 TIMEOUT 펌웨어가 이 때문에 4,096번마다 빠져나가 DONE 을 썼다.)
- 보드 단위 테스트: `verif/board/run_board_tests.py` (intc, gpio, arb, sbc, dma, cc). tb 는 명세(10절)만 보고 작성했다. tb_cc 는 실제 CPU 4개가 테스트용 Worker Firmware(`verif/board/fw/`)를 실행한다.

## 12. 펌웨어 (구현)

- 부트로더 `sw/boot/bootloader.s`: POST(0x555, 0xAAA) → Host Firmware 복사 → User Data 복사(0x260) → BOOT_CTRL = 0. 실패 시 GPIO_OUT = 0xFFF, HALT.
- Host Firmware `sw/host/host_fw.s`. 시스템 변수(표 29 대체): 0x2E0 SLOT0_ST, 0x2E1 SLOT_FID, 0x2E4 CL_BUSY, 0x2E5 CL_READY, 0x2E6 FRAME_ID, 0x2E7 RQ_HEAD, 0x2E8 RQ_TAIL, 0x2E9 DROP_CNT, 0x2EA ERR_CNT, 0x2EB CUR_FID. 결과 큐 0x2F0-0x2FF (8칸 x [frame_id, class]). 슬롯 1개라 DMA_SLOT, CL_SLOT, SLOT1_ST 없음 — 명세서 표 29 수정 필요.
- 부분 결과 형식(하드웨어와 무관한 소프트웨어 약속): 워커 k 의 0x380 + 16k + c (c = 0-9) = 클래스 c 부분 점수(12-bit 부호), 10-15 예비. 점수 = User Data 0x260 + c 의 bias + 네 부분 점수 합, argmax(같으면 낮은 번호). 점수 차가 ±2047 을 넘으면 비교가 틀린다(부호 비트 비교).
- ISR 은 addr, ra, m6, m7, m8 을 스택에 저장/복원(dev_banked 전에는 t0-t2). 핸들러는 이 다섯만 쓴다. DO_FC 는 bias 주소를 ra 에 두고(호출 없음) 루프 끝은 m7 과 10 을 비교한다. TRY_START 는 ra 로 복귀하는 서브루틴(핸들러와 Main 이 같이 씀).
- Main Loop 잠자기: `DI → 할 일 확인 → 없으면 WFI(IE=0, 깨기만) → EI(여기서 진입)`. EI 후 WFI 순서면 핸들러가 WFI 직전에 돌고 WFI 가 다음 irq 까지 잠들어 결과를 놓친다.
- CC_STAT 은 CLUSTER 핸들러 시점에 LOADED=1, BUSY=0 이므로 DONE = 5, TIMEOUT = 9. 읽은 값을 그대로 다시 쓰면 해당 비트가 해제된다.
- GPIO_IN[11:1] 은 0 이라고 가정(RUN 비트만 비교). AND 가 없어 마스킹 비용이 크다.
- `sw/tools/board_model.py`: 보드 기능 모델(Host 는 ISS, 주변장치는 이벤트 근사, 워커는 ISS 4개). `verif/soc/smoke.py` 가 이것으로 기대값을 먼저 확인한다.
- `verif/soc/tb_soc.sv` + `run_soc_tests.py`: RTL 보드 전체 시험(부트 → 프레임 6장 → GPIO_OUT 순서 비교). 시험용 Worker Firmware 는 `verif/board/fw/cc_worker.s`.

## 13. 진행 상황

- dev_banked: 레지스터 12개로 RTL, ISS, 어셈블러, 펌웨어 3개, 시험 펌웨어를 바꾸고 CI 전체 통과(cpu 305, board 6, soc 7, app, UVM 3). Worker 약 29,700클럭(이전 약 32,000). Oasys 합성 확인은 학교 서버에서.
- 완료: 도구, CPU 수정 + 비교 시험, 보드 RTL + 모듈 시험, 부트로더, Host Firmware, CNN 어플리케이션(정수 정확도 0.914, Worker 약 32,500클럭), 보드 전체 시험(시험용 + 실제 CNN), 오류 시나리오 5개(drop, run0, timeout, post, buserr), SVA 5개(bind, --assert), UVM 환경(base, stress, run test), README 갱신.
- 남음: CPU 합성·P&R(학교 서버, Oasys/Nitro). 게이트 수준 tb 와 filelist 를 새 포트(irq, inout_sw 없음)로 다시 만들어야 한다. 명세서 수정(3절, 표 7 funct, 표 29).

## 15. UVM

- CI 의 uvm job 이 Verilator v5.054 를 소스에서 빌드(캐시)하고 chipsalliance/uvm-verilator 의 `uvm-2017-1.0-vlt` 브랜치를 쓴다. `+define+UVM_NO_DPI`. apt 의 5.020 은 UVM 을 못 돌린다.
- scoreboard 는 bus_monitor 가 본 DMA 완료 순서(= Host 가 매기는 frame_id)로 받아들여진 프레임을 알고, SV 기준 모델로 클래스를 예측해 GPIO_OUT 의 (frame_id, class) 와 비교한다. 버려진 프레임은 비교 대상이 아니다.
- coverage 는 covergroup 대신 직접 센다(클래스 10개, 간격 짧음/중간/김).
- Verilator 5.020 SVA: `default disable iff` 미지원, 여러 모듈의 `default clocking cb` 이름 충돌 → 속성마다 `@(posedge clk) disable iff (!rst_n)`.
- RUN = 0 동안 대기하던 프레임은 RUN 이 1 이 된 뒤 다음 Interrupt(보통 다음 FRAME)가 Host 를 깨울 때 시작된다. 그 FRAME 은 슬롯이 READY 라 버려진다 — 설계대로의 동작.

## 14. CNN 구조 (어플리케이션)

- 데이터: 네트워크가 없어 scikit-learn digits(1,797장, 8x8)를 bilinear 로 32x32 로 키워 임계값 6 으로 이진화. 학습용은 크기 0.8-1.1, 이동 ±3, 임계값 4-8 로 4배 증강. 시험 359장.
- 구조: 합성곱 3x3 stride 2 valid 필터 4개(워커 k = 필터 k) → 15x15 ReLU → 5x5 합 pooling → 필터당 특징 9개 → FC 36→10. 워커가 자기 필터의 FC 부분(9x10)까지 계산해 클래스 점수 10개를 내고 Host 가 합 + bias + argmax.
- 정수화: 합성곱 가중치 ±8, 특징 = min(pool >> SHIFT, 31), FC ±15. pooling 합이 2047 을 넘지 않게 합성곱 범위를 작게 잡았다.
- Worker Local SRAM: 코드 0x000-0x143, PTAB 0x144(워커별 블록 주소), 가중치 0x148-0x2FF(워커 4 x 110: conv 9, bias 1, FC 25블록 x 4), 작업 영역 0x390-0x3DE.
- 합성곱 계산: 커널 행별 3픽셀 패턴 표 T_r[8] 을 실행 시작 때 만들고, 묶음 워드에서 창 4개의 패턴을 시프트/뺄셈으로 구한다(AND 가 없어서). 예상 실행 시간 약 2-3만 클럭.
- dev_banked 레지스터 배치: WLOOP 는 m1 = w, m2-m6 = w>>1..w>>5 (m6 은 win0 뒤 w>>6), m7 = 표 값, m8 = T_r, ra = acc, sp = 입력. 시프트 값마다 쓰는 창이 하나뿐이라 그 자리에서 ×8, 뺄셈을 한다(임시 레지스터 불필요). 커널 행 루프는 VR 대신 m8 이 TTEND(0x3D8)에 닿으면 끝. m7 은 WLOOP 에서 임시로 쓰므로 pooling 앞에서 1 로 되돌린다. FC 는 X1 아래 행(m3, m4)의 결과를 쓰지 않으므로 m3 = 가중치 주소, m4 = 임시.
- CI uvm job: 캐시된 Verilator 는 빌드 때 ccache 를 찾아 설정되므로, 캐시 적중 시에도 ccache 를 설치해야 한다 (없으면 verilated 빌드가 'ccache: not found').
