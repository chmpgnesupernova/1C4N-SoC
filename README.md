# 1C4N-SoC
<img width="1280" height="720" alt="슬라이드1" src="https://github.com/user-attachments/assets/4047f8eb-d074-4c67-91b7-5e6923bc0e4d" />

## 1. System Overview

1 Host CPU, 4 NPUs. Real-Time CNN Inference SoC.

2×2 행렬 명령어를 가진 동일한 12-bit CPU 칩 5개를 Host 1개와 Worker(NPU) 4개로 나누어 사용한다. Host 는 Boot ROM 으로 부팅하고, 주변장치 제어와 작업 분배를 담당한다. Worker Cluster 는 합성곱을 병렬로 수행하며, Host 가 부분 결과를 합쳐 최종 분류를 계산한다. 카메라 프레임은 Video DMA 가 Shared RAM 으로 옮기고, Cluster Controller 가 프레임 전체를 Worker 4개의 Local SRAM 에 동시에 쓴다(broadcast). 각 Worker 는 자기 tile_id 에 해당하는 영역만 계산한다. 어플리케이션 프로그램은 Flash 에 두므로 하드웨어 변경 없이 교체할 수 있다.

합성과 P&R 은 CPU 칩만 수행한다. 컨트롤러는 합성 가능한 RTL 로, 메모리는 behavioral 모델로 작성한다.

## 2. Hardware

```
chip/                           CPU 칩 (합성, P&R 대상)
  top/
    top_pkg.sv                  ISA enum (opcode, 행렬 funct, 시스템 funct)
    top_if.sv                   CPU-메모리 인터페이스 (irq 포함)
  rtl/
    cpu_pkg.sv                  CPU 내부 enum
    top_cpu_synth.sv            합성 top
    CORE.sv                     PC, IR, 쓰기 mux, Interrupt 진입 주소
    CPU_CONTROL.sv              디코드, 시퀀스 카운터, IE, WFI
    REGFILE_banked.sv           레지스터 16개
    ALU_CORE.sv                 ALU, MAC 누산
    ADDER.sv                    12-bit 가감산기
    MUL.sv                      6-bit 부호 곱셈기
    Buffer_InOut.sv             양방향 버퍼 (gate-level 시뮬레이션용)
  pnrSrc/
    cpu_padded.v                패드 포함 top (irq 입력, 버스 OE = memwrite)
  tb/
    SRAM.sv                     칩 단위 외부 메모리 모델
    tb_top_cpu.sv               패드 대체 래퍼
    tb_top_cpu_check.sv         명령어 20개, Interrupt directed 테스트

board/                          시스템 RTL
  pkg/
    soc_pkg.sv                  메모리 맵, 레지스터 주소, 벡터, CC 상태 (자동 생성)
    soc_if.sv                   cpu_bus_if, reg_if, cam_if, gpio_if, flash_if
  host/
    host_block.sv               Host CPU, Host SRAM, Boot ROM, 로컬 디코더, IC 연결
  bus/
    sys_bus_ctrl.sv             주소 디코드, BOOT_CTRL, FLASH_ADDR/DATA
    shared_arb.sv               Host 최우선, DMA/CC round-robin
  periph/
    intc.sv                     Interrupt Controller
    video_dma.sv                Video DMA
    cluster_ctrl.sv             Cluster Controller (LOAD, SCATTER 모두 broadcast)
    gpio.sv                     GPIO Controller
  worker/
    worker_node.sv              Worker CPU, Local SRAM, rst_n 에 따른 포트 mux
  mem/
    sram_async.sv               비동기 읽기 SRAM (Host SRAM, Local SRAM, Shared RAM)
    flash.sv                    4,096 × 12-bit Flash
    boot_rom.sv                 Boot ROM
  soc_top.sv                    보드 top
```

## 3. Software

```
sw/
  map/
    soc_map.yaml                메모리 맵 원본
    gen_map.py                  soc_pkg.sv, soc_map.inc 생성
    soc_map.inc                 어셈블리용 레지스터 주소 (자동 생성)
  tools/
    asm.py                      어셈블러 (라벨, .EQU, .INCLUDE, 레지스터 별칭)
    iss.py                      명령어 시뮬레이터 (Interrupt, 주변장치 모델)
    mkflash.py                  펌웨어와 User Data 를 flash.hex 로 묶음
  boot/
    bootloader.s                POST, Host Firmware 와 User Data 복사 → boot_rom.hex
  host/
    host_fw.s                   초기화, Interrupt 핸들러, 프레임 큐, 클러스터 제어, FC, GPIO 출력
  worker/
    worker_fw.s                 타일 합성곱, DONE 쓰기
  app/                          CNN 어플리케이션: 32×32 binary 이미지 숫자 인식
    train.py                    학습 (1워드에 8픽셀, 프레임 1장 128워드)
    quantize.py                 가중치 양자화, 가중치 이미지 생성
    golden.py                   정수 CNN golden 모델
  tests/
    worker_timeout.s            DONE 을 쓰지 않는 Worker Firmware (TIMEOUT)
    host_bad_addr.s             잘못된 주소를 쓰는 Host Firmware (DMA ERR, BUS_ERR)
  build/
    boot_rom.hex                Boot ROM 이미지
    flash.hex                   Flash 이미지
```

## 4. Verification

```
verif/                          검증 (UVM + Verilator)
  cpu/
    tb_cpu_random.sv            랜덤 명령어 실행, ISS 결과 비교
  uvm/
    soc_tb_top.sv               UVM top, DUT 연결
    agents/
      cam_agent.sv              카메라 driver, monitor
      gpio_agent.sv             RUN 스위치 driver, GPIO_OUT monitor
      bus_monitor.sv            Host 버스, Shared RAM 포트 감시
    env/
      soc_env.sv                env
      soc_scoreboard.sv         결과 비교
      soc_ref_model.sv          정수 CNN 기준 모델
      soc_coverage.sv           functional coverage
    seq/
      soc_seq_lib.sv            랜덤 프레임, 프레임 간격, RUN 토글
    tests/
      soc_test_lib.sv           정상, 오류 시나리오 test
  sva/
    cpu_sva.sv                  Interrupt 진입, IE
    sbc_sva.sv                  중재, BUS_ERR
    intc_sva.sv                 대기, 우선순위
    dma_sva.sv                  FULL, BUSY, OVF, ERR
    cc_sva.sv                   상태 전이, TIMEOUT
    sva_bind.sv                 RTL 에 bind
  sim/
    Makefile                    Verilator 빌드, 실행
    soc.f                       파일 목록
```
