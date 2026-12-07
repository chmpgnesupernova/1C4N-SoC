# Project Directory Structure

이 프로젝트는 500nm 공정 기반 12비트 커스텀 NPU(MAC/ALU 통합 구조) 설계 및 물리적 구현(P&R)을 위한 디렉토리 구조로 구성되어 있습니다. 각 폴더 및 파일의 역할은 다음과 같습니다.

## Directory Tree

* **`build/`**
  * 시뮬레이션의 vcd 파형을 저장하는 저장소.
* **`Config/`**
  * 합성 및 P&R 툴(Oasys, Nitro) 구동을 위한 초기 설정 파일(Tech 파일, 공정 라이브러리 경로 등)이 위치합니다.
* **`filelist/`**
  * 시뮬레이터 및 합성 툴에 인가할 소스 코드 목록 파일(`.f`) 저장소입니다.
* **`GDS/`**
  * 최종 테이프아웃(Tape-out)을 위한 GDSII 물리 레이아웃 파일 저장소입니다.
* **`logs/`**
  * 시뮬레이션의 로그를 기록합니다. 주로 퀘스타심 로그를 기록합니다.
* **`Nitro_output/`**
  * Siemens EDA Nitro-SoC (P&R 툴) 실행 결과물(배치배선 완료된 넷리스트, 레이아웃 DB 등)이 저장됩니다.
* **`nitroLogs/`**
  * Nitro-SoC P&R 진행 과정에서 발생하는 세부 로그 파일(DRC, 라우팅 혼잡도 등 확인용)및 중간 저장 세션 db를 저장합니다.
* **`oasysLogs/`**
  * Siemens EDA Oasys-RTL 논리 합성 과정에서 발생하는 로그 파일입니다.
* **`output/`**
  * Oasys-RTL 합성 결과물(Gate-level Netlist)을 베릴로그 파일로 저장하는 아웃풋 파일 저장소입니다.
* **`pnrSrc/`**
  * P&R(Place & Route) 단계에서 특별히 요구되는 소스 파일이 위치합니다.
* **`prm/`**
  * 설계를 위한 서버 내 라이브러리 및 공정 베릴로그 원본파일들이 위치한 바로가기 경로입니다. 이 하위 목록은 절대 수정 금지.
* **`program/`**
  * 12비트 커스텀 ISA 기반 어셈블리 펌웨어 코드(`.s`), 헥스 파일(`.hex`)이 포함되어 있습니다.
* **`report/`**
  * Oasys 및 Nitro에서 생성된 면적(Area), 전력(Power), 타이밍(Timing), 설계 규칙 검사(DRC/LVS) 리포트가 저장됩니다.
* **`rtl/`**
  * 칩의 핵심 논리 회로 소스 코드 (SystemVerilog/Verilog 파일, 예: 코어 데이터패스, LCA, 월러스 트리)가 위치합니다.
* **`sdc/`**
  * Synopsys Design Constraints (SDC) 파일입니다. 타겟 클럭(20MHz/50ns) 및 I/O 딜레이 등 타이밍 제약 조건을 정의합니다.
* **`sdf/`**
  * Standard Delay Format (SDF) 파일입니다. P&R 완료 후 추출된 물리적 배선 지연(RC Delay) 정보를 저장하여 Post-P&R 시뮬레이션에 사용합니다.
* **`sim_lib/`**
  * vsim 실행을 위한 컴파일 라이브러리 저장소입니다.
* **`tb/`**
  * RTL 및 Gate-level 시뮬레이션을 위한 최상위 테스트벤치(Testbench) 소스 코드가 포함되어 있습니다.
* **`tools/`**
  * 펌웨어 빌드 및 펌웨어 벨리데이션용 커스텀 유틸리티 스크립트(Python3) 저장소입니다.
* **`top/`**
  * 칩의 탑 패키지 및 인터페이스를 모아놓은 소스 코드 저장소입니다.

## Scripts
* **`00_run_compile.sh`**
  * 프로젝트 전체 합성 또는 시뮬레이션을 일괄 실행하기 위한 메인 쉘 스크립트입니다.