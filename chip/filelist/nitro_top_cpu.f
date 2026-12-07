./top/top_pkg.sv
./top/top_if.sv
./Nitro_output/cpu_nitro.v
//./pnrSrc/NSPL_0p5um_Digital_CMOS_2P3M_5V_V1p1_12T_std.v

// 서버에서 아래 줄을 실제 I/O 패드 타이밍 모델 경로로 바꾸고 앞의 // 를 지우세요.
// 경로는 프로젝트 루트 기준 또는 절대 경로로, 파일이 여러 개면 한 줄에 하나씩 적으세요.

./pnrSrc/etri050_io_sim.v
./pnrSrc/etri050_std.v
./rtl/Buffer_InOut.sv
./tb/SRAM.sv
./tb/tb_top_cpu_check_nitro.sv
