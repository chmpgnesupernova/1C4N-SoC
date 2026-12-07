# 1C4N-SoC

## 1. System Overview

1 Host CPU, 4 NPUs. Real-Time CNN Inference SoC.

2×2 행렬 명령어를 가진 동일한 12-bit CPU 칩 5개를 Host 1개와 Worker(NPU) 4개로 나누어 사용한다. Host 는 Boot ROM 으로 부팅하고, 주변장치 제어와 작업 분배를 담당한다. Worker Cluster 는 합성곱을 병렬로 수행하며, Host 가 부분 결과를 합쳐 최종 분류를 계산한다. 카메라 프레임은 Video DMA 가 Shared RAM 으로 옮긴다. 어플리케이션 프로그램은 Flash 에 두므로 하드웨어 변경 없이 교체할 수 있다.

합성과 P&R 은 CPU 칩만 수행한다. 컨트롤러는 합성 가능한 RTL 로, 메모리는 behavioral 모델로 작성한다.

## 2. Source

```
chip/       CPU 칩 (합성, P&R 대상)
  top/      top_pkg (ISA enum), top_if (CPU-메모리 인터페이스)
  rtl/      CORE, CPU_CONTROL, REGFILE (레지스터 16개), ALU_CORE, ADDER, MUL
  pnrSrc/   패드 포함 top (irq 입력, 버스 OE = memwrite)
  tb/       칩 단위 directed 테스트 (명령어 20개, Interrupt)

board/      시스템 RTL
  pkg/      soc_pkg (메모리 맵, 레지스터, 벡터), soc_if (버스 인터페이스)
  host/     host_block: Host CPU, Host SRAM, Boot ROM, 로컬 디코더, Interrupt Controller
  bus/      sys_bus_ctrl (주소 디코드, BOOT_CTRL, Flash 레지스터)
            shared_arb (Host 최우선, DMA/CC round-robin)
  periph/   intc, video_dma, cluster_ctrl, gpio
  worker/   worker_node: Worker CPU, Local SRAM, rst_n 에 따른 포트 mux
  mem/      sram_async, flash, boot_rom (behavioral)
  soc_top   보드 top

sw/         펌웨어와 도구 (3. Software)

verif/      검증 (UVM + Verilator)
  cpu/      랜덤 명령어와 ISS 결과 비교
  uvm/      agent (카메라, GPIO, 버스 모니터), env (scoreboard, 기준 모델, coverage), sequence, test
  sva/      concurrent assertion, RTL 에 bind
  sim/      Makefile, 파일 목록
```

## 3. Software

```
sw/
  map/      soc_map.yaml: 메모리 맵 원본 → soc_pkg.sv, soc_map.inc 생성
  tools/    asm.py: 어셈블러 (라벨, .EQU, .INCLUDE, 레지스터 별칭)
            iss.py: 명령어 시뮬레이터 (Interrupt, 주변장치 모델)
            mkflash.py: 펌웨어와 User Data 를 flash.hex 로 묶음
  boot/     부트로더: POST, Host Firmware 와 User Data 복사, Host Firmware 시작
  host/     Host Firmware: 초기화, Interrupt 핸들러, 프레임 큐, 클러스터 제어, FC, GPIO 출력
  worker/   Worker Firmware: 타일 합성곱, DONE 쓰기
  app/      CNN 어플리케이션: 32×32 binary 이미지 숫자 인식
            1워드에 8픽셀, 프레임 1장 128워드
            학습, 양자화, 가중치 이미지, golden 모델
  tests/    오류 시나리오용 Flash 이미지
```
