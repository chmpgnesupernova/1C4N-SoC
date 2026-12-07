# DDL_KHU_Team08_CPU 칩 인수인계 패키지

DDL 2026 2차 프로젝트 8조가 설계한 칩을 다음 프로젝트 팀에 넘기기 위한 묶음입니다. 이 문서를 가장 먼저 읽고, 명령어는 `ISA_Specification_v1_5.md`를 기준으로 삼으십시오. 다른 문서와 값이 다르면 이 문서와 ISA v1.5가 우선입니다(아래 6절).

작성: 2026-12-04, 8조 하건수 (TB·어셈블리 담당)

---

## 1. 칩 요약

| 항목 | 내용 |
| --- | --- |
| 공정 / 크기 | ETRI 500 nm (NSPL 0.5 µm 2P3M 5 V), 1 mm × 1 mm, 패드 28개 |
| 구조 | 12비트 명령어 기반 CPU, 2×2 행렬 명령어(MAT)를 데이터패스에 통합 |
| 메모리 | 칩 외부 SRAM 1024 × 12비트 1개를 명령어와 데이터가 함께 사용 (폰 노이만) |
| 레지스터 | `x0`(항상 0), `x1`~`x10`. 리셋으로 초기화되지 않음 |
| 주소 | PC 9비트(명령어는 `0x000`~`0x1FF`에만 둘 수 있음), 데이터 주소 10비트(`0x000`~`0x3FF`) |
| 곱셈 | `MMULSW`는 각 원소의 하위 6비트를 부호 있는 값(−32~31)으로 곱함. 결과는 12비트에서 넘치면 잘림(포화 없음) |
| 최종 클럭 | **65 ns (약 15.4 MHz)**, 최종 P&R·사인오프 기준 |

## 2. 최종본과 사인오프 결과

| 항목 | 결과 | 파일 |
| --- | --- | --- |
| 레이아웃 | 최종 GDS | `GDS/DDL_KHU_Team08_CPU.gds` |
| P&R 넷리스트 | 2026-11-27 Nitro 출력 | `Nitro_output/cpu_nitro.v` |
| 지연 정보 | Nitro SDF | `sdf/cpu.sdf` |
| P&R 타이밍 제약 | 주기 65 ns, setup 불확실성 5 ns, 입출력 지연 5.5 ns | `sdc/pad_sdc.sdc`, `nitro_reports/clocks.rpt` |
| Setup | 최악 slack +1.303 ns, 위반 없음 | `nitro_reports/setup_timimg.rpt` |
| Hold | 최악 slack +1.174 ns, 위반 없음 | `nitro_reports/hold_timimg.rpt` |
| DRC (Calibre) | 결과 0건 | `calibreLogs/drc.summary` |
| LVS (Calibre) | CORRECT (`cpu_padded`) | `calibreLogs/lvs.report`, `lvsSrc/DDL_KHU_Team08_CPU.cdl` |
| 합성 (Oasys, 50 ns 제약) | 셀 1,052개, 면적 633,370 µm² (레지스터 파일 361,958 / 코어 161,856), slack +3.9 ns | `report/` |

## 3. 핀과 외부 메모리 연결

실제 패드 이름은 `pnrSrc/cpu_padded.v` 기준입니다. 신호 26개와 전원 2개(VDD, VSS)로 28개입니다.

| 핀 | 방향 | 폭 | 역할 |
| --- | --- | --- | --- |
| `clk` | 입력 | 1 | 클럭 (65 ns) |
| `rst_n` | 입력 | 1 | 리셋, 0일 때 리셋 |
| `data_bus` | 양방향 | 12 | 명령어 인출, 데이터 읽기, 데이터 쓰기를 한 버스로 나눠 씀 |
| `sram_adder` | 출력 | 10 | 메모리 주소 (철자가 `adder`인 것은 원래 이름 그대로) |
| `memwrite` | 출력 | 1 | 1이면 클럭 상승 에지에 메모리 쓰기 |
| `inout_sw` | 출력 | 1 | 버스 방향. 1이면 칩이 버스를 구동(쓰기), 0이면 외부 메모리가 구동(읽기) |

외부 메모리 동작은 `tb/SRAM.sv`를 그대로 따르면 됩니다.
- 읽기는 비동기입니다. 주소가 나오면 같은 클럭 안에 데이터를 버스에 올려야 합니다.
- 쓰기는 `memwrite = 1`일 때 상승 에지에서 동기로 이루어집니다.
- `inout_sw = 1`인 동안 메모리 쪽은 버스를 High-Z로 놓아야 합니다.
- 리셋 후 PC는 `0x000`에서 인출을 시작합니다. 메모리에 펌웨어 hex(1024워드)를 미리 넣어 둡니다.

## 4. 프로그램 작성 흐름

1. 어셈블리(`.s`)를 작성합니다. 문법과 예제는 `ISA_Specification_v1_5.md` 4~5절에 있습니다.
2. ISS로 실행해 보고 hex를 만듭니다.
   ```bash
   python3 tools/program_verify.py my_prog.s --dump-hex program/firmware.hex
   ```
3. 테스트벤치에서 `+DATA=<hex 경로>`로 메모리를 채워 실행합니다. 값을 주지 않으면 `tb/SRAM.sv`는 `./program/firmware.hex`를 읽습니다.
4. 큰 행렬 연산은 아래 예제의 "주소 표 루프"를 그대로 가져다 쓰는 것을 권합니다. PC가 9비트라 코드를 펼쳐 쓰면 512워드를 넘기 쉽습니다.

| 예제 | 내용 | 규모 |
| --- | --- | --- |
| `program/integrity_check.s` | ISA 16개 명령어 회귀 검사 (`program/firmware.hex`가 이 프로그램) | 36명령 |
| `program/program_fc4x4_loop.s` + `light_sensor_cases_gen.py` | 4×4 행렬 × 4×4 입력, 주소 표 루프. 데모 데이터로 조도 센서 4가지 경우 | 코드 30워드 + 표 25워드, 약 360클럭 |
| `fc8x8/` | 8×8 행렬 연산 `Y = floor((W·X + C − B) / 4)`. 양자화 FC 레이어(`dense_int`)와 센서 스무딩(`smoothing`) | 코드 68워드 + 표 193워드, 약 3,220클럭 |

`fc8x8`에서 데이터를 바꿀 때는 `.s`나 hex를 직접 고치지 말고 `fc8x8/generate.py`의 사례 함수를 수정하십시오. 실행할 때마다 다시 생성되고 곱셈 입력 범위와 12비트 범위를 자동으로 검사합니다. 메모리 맵은 W `0x100`, X `0x140`, C `0x180`, B `0x1C0`, Y `0x200`, 임시 `0x240`~`0x24F`, 주소 표 `0x250`~`0x310`입니다.

## 5. 처음 실행하는 순서 (서버, 이 폴더를 프로젝트 루트로)

```bash
# 0) 공정 라이브러리 바로가기 연결 (이전 프로젝트 폴더의 prm 과 같은 대상)
ln -s <서버의 PDK 경로> prm

# 1) ISA 16개 명령어 검사: RTL / 합성 넷리스트 / 최종 레이아웃 넷리스트 + SDF
bash run_compile_all_ISA.sh
bash syn_run_verify_ISA.sh
bash nitro_run_verify_ISA.sh          # "ALL 16 ISA INSTRUCTIONS TEST PASS!" 확인

# 2) 8x8 응용: iss / rtl / synth / nitro(SDF 최대 지연) / nitro_min(SDF 최소 지연)
bash fc8x8/run.sh nitro               # 결과: fc8x8/results/nitro/summary.csv

# 3) 4x4 응용: synth / nitro / nitro_min  (rtl 모드는 6절 1번 참고)
bash run_light_sensor_cases.sh nitro
```

- `filelist/top_cpu.f`와 `filelist/syn_top_cpu.f`의 첫 줄은 `./prm/...` 표준 셀 모델을 읽으므로 0번 단계가 필요합니다. `nitro_top_cpu.f`와 `fc8x8/run.sh`는 `pnrSrc/` 안의 모델을 써서 `prm` 없이도 돕니다.
- 합성은 `bash syn_run_oasys.sh`, P&R은 `bash run_PnR.sh`(Nitro 실행 후 `Config/etri050_nitro.tcl`)입니다. 둘 다 `prm`이 필요합니다.
- 정상 경고: `vsim-2685/3722`(core/regfile의 clk 포트 미연결, CTS 결과), `vsim-16066`(음수 지연을 0으로 처리), onbreak/onerror 매크로 경고.

## 6. 알려진 문제와 주의사항

1. **`run_light_sensor_cases.sh rtl`은 실행되지 않습니다.** 존재하지 않는 `filelist/top_cpu_synth.f`를 읽습니다. synth/nitro/nitro_min 모드는 정상입니다. RTL로 돌리려면 `fc8x8/run.sh`처럼 `filelist/top_cpu.f`의 `./rtl/` 줄을 읽도록 고치십시오.
2. **ISS의 `ADDI`가 칩과 다르게 동작합니다.** 칩(RTL)은 즉치값을 0~15로 더하지만, `tools/program_verify.py`(282행)는 8~15를 −8~−1로 해석합니다. 즉치값 0~7만 쓰면 결과가 같습니다. 고치려면 282행을 `imm4 = rs`로 바꾸십시오. 어셈블러도 음수 즉치값을 받아들이니 `ADDI x9, -1` 같은 코드는 쓰지 마십시오(+15가 더해짐).
3. **테스트벤치 클럭이 통일되어 있지 않습니다.**

   | 테스트벤치 | 주기 |
   | --- | --- |
   | `tb/tb_top_cpu_check.sv`, `tb/tb_top_cpu_check_syn.sv` | 55 ns |
   | `tb/tb_fc4x4_cases.sv` | 60 ns |
   | `tb/tb_top_cpu_check_nitro.sv`, `fc8x8/tb_fc8x8.sv` | 65 ns (최종) |

   칩 기준으로 확인하려면 `always #32.5ns clk = ~clk;`(65 ns)로 맞추십시오.
4. **일부 문서의 값이 옛 버전입니다.** `인수인계.md` 상단 스냅샷과 `Directory_Details.md`는 50 ns / 20 MHz로 적혀 있습니다. `인수인계.md`는 ADDI를 부호 있는 −8~+7로 적고 있으나 ISA v1.5와 RTL은 0~15입니다. `cpu_interface_pinmap_specification.md`는 50 ns, 옛 포트 이름(`instr`, `addr`, `ctrl`)을 씁니다. 클럭은 이 문서 2절, 핀 이름은 3절을 따르십시오. `인수인계.md`는 8조의 작업 이력으로 참고만 하면 됩니다.
5. **SDF에는 hold 검사 항목이 없습니다.** SDF에는 SETUP 검사만 있고, 음수 INTERCONNECT 최소 지연 633개는 Questa가 0으로 바꿉니다. 그래서 `nitro_min` PASS는 "최소 지연에서도 기능이 맞다"는 의미입니다. 정적 hold 분석은 Nitro 보고서(2절, +1.174 ns)를 보십시오.
6. **`Nitro_output/cpu_nitro.v`(11/27)는 60 ns 실행 때의 넷리스트와 회로가 같습니다**(헤더 날짜만 다름). 65 ns는 같은 배치배선에 제약만 바꿔 사인오프한 것으로 보입니다.

## 7. 이 패키지에 넣지 않은 것

| 항목 | 이유 / 필요할 때 |
| --- | --- |
| `prm/`, `RuleDeck/`, `eldo/Model_Parameter/`, `PEXSrc/LPE_LIB/` | 학교 서버의 공정 라이브러리. 서버에서 직접 연결 |
| `nitroLogs/db/` (Nitro 데이터베이스) | 레이아웃을 Nitro에서 다시 열어 고칠 때만 필요. 8조 원본 폴더에서 최종 DB(`drc_pass_65ns` 또는 `DDL_KHU_Team08_CPU_DB`, 8조 P&R 담당 확인 필요)를 따로 복사 |
| `PEXSrc/DDL_KHU_Team08_CPU.pex.netlist`(48 MB), `eldo/` | 기생 성분 추출 넷리스트와 Eldo 트랜지언트 시뮬레이션. 아날로그 검증을 할 때만 필요 |
| `build/`, `logs/`, `sim_lib/`, `results/`, `trash/` | 실행하면 다시 생기는 출력물과 폐기 파일 |
| 옛 GDS·넷리스트, `rtl/achive`, `rtl/old_ver`, `rtl/Yong_version`, `walsh8x8/`, 옛 4x4 스크립트 | 최종본과 다른 이전 버전 |

## 8. 폴더 구성

| 폴더 | 내용 |
| --- | --- |
| `top/`, `rtl/` | 설계 원본 (합성에 쓰인 10개 파일만) |
| `tb/` | 외부 SRAM 모델, 패드 대체 래퍼, ISA 검사 tb, 4x4 응용 tb |
| `tools/` | 어셈블러, ISS 검증기(`program_verify.py`), GDS 포트 검사 |
| `program/`, `fc8x8/` | 펌웨어 예제와 사례 생성기 |
| `filelist/` | 시뮬레이션 소스 목록 (RTL / 합성 / Nitro) |
| `sdc/`, `Config/` | 합성·P&R 제약과 tcl 스크립트 |
| `output/`, `report/` | 합성 넷리스트와 합성 리포트 |
| `pnrSrc/`, `Nitro_output/`, `sdf/` | 패드 포함 top, I/O·셀 시뮬레이션 모델, 최종 넷리스트와 SDF |
| `GDS/`, `lvsSrc/`, `calibreLogs/`, `nitro_reports/` | 최종 레이아웃과 사인오프 결과 |

파일 목록과 체크섬은 `MANIFEST.txt`에 있습니다.
