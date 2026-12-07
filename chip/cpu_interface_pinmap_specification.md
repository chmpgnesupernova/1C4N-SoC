## 커스텀 CPU 탑 레벨 인터페이스 및 핀맵 명세서 (UVM 검증용)

본 문서는 ETRI 500nm 공정용 12-bit 커스텀 CPU와 외부 SRAM 간의 통신 인터페이스(`top_if`) 및 주요 하드웨어 스펙을 정의합니다. UVM 검증팀은 본 명세를 바탕으로 Driver, Monitor, Scoreboard를 설계해야 합니다.

### 1. 코어 기본 스펙 (Core Specification)

* **아키텍처:** 폰 노이만 아키텍처 (Von Neumann) - 명령어와 데이터 버스 공유
* **타겟 공정 및 동작 주파수:** ETRI 500nm / 20MHz (Clock Period: 50ns)
* **데이터 버스 폭 (INT_WIDTH):** 12 비트
* **주소 버스 폭 (MEM_ADDR):** 10 비트 (총 1.5 KB 메모리 공간 접근)
* **인터페이스 타이밍 (Testbench 기준):** 
  * `Timeunit / Timeprecision`: 1ns / 1ps
  * `Setup Time`: 3.5ns
  * `Hold Time`: 0.5ns

---

### 2. Top 레벨 인터페이스 핀맵 (`top_if` 기준)

이 핀맵은 `CPU_if` (CPU 관점) 모드포트(modport)를 기준으로 작성되었습니다.

| 포트명 | 방향 (CPU 기준) | 비트 폭 | 타입 | 기능 설명 (Description) |
| :--- | :--- | :--- | :--- | :--- |
| `clk` | Input | 1-bit | `bit` | 시스템 메인 클럭 (20MHz, 50ns) |
| `instr` | **Inout** | 12-bit | `instr_t` | **단일 양방향 버스.** <br>1. 명령어 인출 (Fetch)<br>2. SRAM 데이터 읽기 (Load)<br>3. SRAM 데이터 쓰기 (Store) 용도로 시분할 사용됨. |
| `addr` | Output | 10-bit | `addr_t` | SRAM 접근용 주소 버스. 명령어 주소(PC)와 데이터 주소(ALU 계산값)가 MUXing 되어 출력됨. |
| `ctrl` | Output | 1-bit | `logic` | **양방향 버스(`instr`) 방향 제어 신호.** <br> - `0`: CPU가 데이터를 읽음 (SRAM -> CPU). <br> - `1`: CPU가 데이터를 씀 (CPU -> SRAM). 외부 버퍼를 Output 모드로 염. |
| `memwrite` | Output | 1-bit | `logic` | SRAM 쓰기 인에이블(Write Enable) 신호. `ctrl`이 `1`로 열려있는 상태에서, 실제로 메모리에 데이터가 써지는 찰나의 1클럭에만 `1`로 스트로브(Strobe)됨. |

---

### 3. UVM 검증을 위한 주요 체크포인트 (Verification Checkpoints)

#### 3.1. 양방향 버스 (Inout) 드라이빙 규칙
폰 노이만 구조의 특성상 UVM Driver(또는 SRAM 모델)는 `instr` 버스에 항상 값을 강제 인가(Drive)하면 안 됩니다.
* CPU가 데이터를 **Store** 할 때(`ctrl == 1`), SRAM 측 Driver는 반드시 출력을 `12'bz` (High-Z) 상태로 전환하여 버스 충돌(X값 발생)을 방지해야 합니다.

#### 3.2. MMULSW (Store-on-the-fly) 검증 주의사항
커스텀 명령어인 `MMULSW` (2x2 행렬곱 후 즉시 저장)는 총 14 사이클이 소요됩니다.
* 이 연산의 결과는 코어 내부의 레지스터(`x1~x10`)에 저장되지 않습니다. 
* 대신 카운터 사이클 **3, 6, 9, 12** 시점에 `memwrite = 1` 신호와 함께 완성된 행렬 원소 4개가 차례대로 `instr` 버스를 타고 SRAM으로 방출됩니다.
* **Scoreboard 설계:** 레지스터 파일의 Write-back 단계가 아닌, `top_if`의 `instr` 버스와 `addr` 버스의 트랜잭션을 직접 스누핑(Snooping)하여 참조 모델(Reference Model)과 비교해야 합니다.

#### 3.3. PC 스톨 (Stall) 동작 확인
행렬 연산(MAT 명령어)이나 LW, SW 명령어 등 멀티 사이클이 필요한 명령어가 실행될 때는 `is_data_done` 내부 신호에 의해 PC가 증가하지 않고 제자리에 머뭅니다. Monitor는 `addr` 포트의 주소가 일정 사이클 동안 변하지 않는 것을 관찰하여 명령어의 종료 시점을 파악할 수 있습니다.