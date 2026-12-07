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

## 2. 미정 사항

- Worker Firmware LOAD 방식: Flash 0x400-0x7FF(1,024워드) 중 어느 범위를 Local SRAM 어디로 복사하는지, 부트로더처럼 첫 워드를 길이로 쓰는지, 몇 워드인지. cluster_ctrl 의 파라미터(`soc_pkg`)로 격리해 두고 정해지면 그 부분만 고친다.
- 32×32 프레임에 맞춘 Shared RAM 배치, Video DMA 픽셀 형식, 타일 분배 (3절).

## 3. 명세서 수정 필요

32×32, 1워드 8픽셀로 바뀌면서 8×8 기준인 곳 (쪽수는 PDF 기준):

| 쪽 | 위치 | 현재 내용 |
| --- | --- | --- |
| 18 | 3.4 첫 단락 | 프레임 8 × 8, 픽셀 1개 = 1워드 |
| 19 | 표 21 | `cam_data` 8-bit "픽셀 값" |
| 19 | 3.4.3 1번, 4번 | 픽셀 64개, 64워드 전송 |
| 19 | 3.4.4 | DMA_DST 부터 64워드 범위 검사 |
| 21 | 3.5.4, 표 24 | 8 × 8 입력, 3 × 3 합성곱, 6 × 6 출력, 5 × 5 타일, 2픽셀 겹침 |
| 24 | 표 28 | 프레임 슬롯 2개 각 64워드, 부분 결과 4 × 16 |
| 15 | 표 14 | Worker 입력 0x300-0x37F, 출력 0x380-0x3EF |
| 21 | 표 23 GATHER | 0x380 부터 16워드 |
| 26 | 4.2.5 | 0x380 + 16k 부터 16워드 |

함께 정해야 할 것:
- Shared RAM 448워드: 슬롯 128워드 2개(256) + 부분 결과(64) = 320, 남는 128워드에 System Data(32), User Data(128), 스택(96)이 들어가지 않는다. 슬롯 1개로 줄이거나 User Data, 스택 축소.
- 8픽셀을 1워드로 묶는 위치(카메라 또는 DMA), DMA 내부 버퍼 크기.
- 비트 묶음 픽셀을 Worker 가 풀어 쓰는 방법, 타일 크기와 겹침.
- Worker 입력 영역 128워드에 프레임 전체가 들어가므로, 타일만 넣을지 전체를 넣을지.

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
- 명령어별 클럭 수 (CPU_CONTROL 카운터에서 읽은 값, 인출 클럭 포함, 시뮬레이션으로 확인 필요): ADD/SUB/ADDI/SRAI/LIM/BNEZ 1, LW 2, SW 3, MADD/MSUB 4, MLWX 5, MSWX 6, MMULSW 13.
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

## 5. 레지스터 번호

| 번호 | 이름 | 비고 |
| --- | --- | --- |
| 0 | zero | 항상 0 |
| 1-4 | m1-m4 | X1 (행 우선 00, 01, 10, 11) |
| 5-8 | m5-m8 | X2 |
| 9 | ra | |
| 10 | addr | LIM 목적지 (기존 x10 과 같음) |
| 11 | ira | Interrupt 복귀 주소, 사용자 코드 사용 금지 |
| 12 | sp | 마지막 항목을 가리킴, 위로 쌓음 |
| 13-15 | t0-t2 | |

## 6. 펌웨어 개발 메모

- 하드웨어와 펌웨어 사이 약속(ISA, 메모리 맵, 레지스터 비트 의미, 쓰기 1 해제 비트, 읽기 부작용 레지스터 FLASH_DATA)을 먼저 고정하면 펌웨어는 ISS 에서 독립 개발 가능.
- Worker Firmware 는 Local SRAM 만 쓰므로 거의 완전히 독립. 부트로더는 Flash 레지스터와 BOOT_CTRL 모델만 필요. Host Firmware 는 ISS 에 주변장치 Python 모델이 필요.
- ISS 클럭 수를 RTL 과 똑같이 맞춘다(4절). RUN 4,096클럭 TIMEOUT, 프레임 처리율(OVF, DROP) 예측에 쓴다.
- RTL 통합으로만 확인되는 것: Interrupt 도착 시점, 중재 대기, Main Loop DI/EI 구간 경쟁 상태, Worker 실제 실행 시간.

## 7. 검증 메모

- 오류 시나리오: OVF(cam_agent 빠른 프레임), 슬롯 없음/DROP(RUN = 0 상태 연속 프레임), TIMEOUT(`sw/tests/worker_timeout.s`), DMA ERR/BUS_ERR(`sw/tests/host_bad_addr.s`), POST 실패(`sram_async.sv` stuck-bit 주입 hook).
- 기준 모델: `sw/app/golden.py`(Python) 기준, scoreboard 의 `soc_ref_model.sv` 가 같은 계산. 고정 프레임으로 두 모델 일치 확인.
- Verilator 의 UVM 지원 범위는 버전마다 다르다. 서버 Verilator 버전 확인 필요.

## 8. 작업 환경

- 클라우드 작업 공간에는 Verilator, iverilog, Questa 가 없고 패키지 설치가 막혀 있다. 시뮬레이션은 서버에서.
- 브랜치: 개발은 `dev` 에서 하고, 단계마다 사용자가 `main` 으로 머지한다. 작업 시작 전 `origin/main` 변경(사용자가 main 에서 직접 고친 README 등)을 `dev` 에 머지해 둔다.
- shallow clone 의 fetch refspec 이 main 만 가리켜서 `origin/dev` 가 안 생긴 적이 있다. `git config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'` 로 해결.
- PR 생성: `gh pr create` 는 GraphQL 이 막혀 실패한다. `gh api repos/chmpgnesupernova/1c4n-soc/pulls -f title=... -f head=... -f base=main -f body=...` 사용.
- push: `git -c push.negotiate=true push` (shallow clone).
