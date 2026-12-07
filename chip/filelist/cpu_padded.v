module cpu_padded (
    input          clk,
    input          rst_n,
    inout   [11:0] data_bus,
    output  [9:0]  sram_adder,
    output         memwrite,
    output         inout_sw
);
    // input       VDD,VSS;
   
   wire 	     VDD,VSS;
   
   wire clk_int, rst_n_int;
   wire [11:0] data_in, data_out;
   wire [9:0] sram_adder_int;
   wire inout_sw_int;
   wire memwrite_int;

   top_cpu_synth i0 (
       .clk(clk_int), .rst_n(rst_n_int),
       .data_in(data_in), .data_out(data_out),
       .sram_addr(sram_adder_int), .memwrite(memwrite_int),
       .inout_sw(inout_sw_int)
   );

    POB4 u_pad_memwrite (
        .PAD (memwrite),         
        .A   (memwrite_int),   
        .VDD (VDD),
        .VSS (VSS)
    );

    POB4 u_pad_inout_sw (
        .PAD (inout_sw),         
        .A   (inout_sw_int),   
        .VDD (VDD),
        .VSS (VSS)
    );

    POB4 u_pad_sram_adder0 (
        .PAD (sram_adder[0]),         
        .A   (sram_adder_int[0]),   
        .VDD (VDD),
        .VSS (VSS)
    );

    POB4 u_pad_sram_adder1 (
        .PAD (sram_adder[1]),         
        .A   (sram_adder_int[1]),   
        .VDD (VDD),
        .VSS (VSS)
    );

    POB4 u_pad_sram_adder2 (
        .PAD (sram_adder[2]),         
        .A   (sram_adder_int[2]),   
        .VDD (VDD),
        .VSS (VSS)
    );

    POB4 u_pad_sram_adder3 (
        .PAD (sram_adder[3]),         
        .A   (sram_adder_int[3]),   
        .VDD (VDD),
        .VSS (VSS)
    );

    POB4 u_pad_sram_adder4 (
        .PAD (sram_adder[4]),         
        .A   (sram_adder_int[4]),   
        .VDD (VDD),
        .VSS (VSS)
    );

    POB4 u_pad_sram_adder5 (
        .PAD (sram_adder[5]),         
        .A   (sram_adder_int[5]),   
        .VDD (VDD),
        .VSS (VSS)
    );

    POB4 u_pad_sram_adder6 (
        .PAD (sram_adder[6]),         
        .A   (sram_adder_int[6]),   
        .VDD (VDD),
        .VSS (VSS)
    );

    POB4 u_pad_sram_adder7 (
        .PAD (sram_adder[7]),         
        .A   (sram_adder_int[7]),   
        .VDD (VDD),
        .VSS (VSS)
    );

    POB4 u_pad_sram_adder8 (
        .PAD (sram_adder[8]),         
        .A   (sram_adder_int[8]),   
        .VDD (VDD),
        .VSS (VSS)
    );

    POB4 u_pad_sram_adder9 (
        .PAD (sram_adder[9]),         
        .A   (sram_adder_int[9]),   
        .VDD (VDD),
        .VSS (VSS)
    );

    PBCT4 u_pad_data_bus0 (
        .PAD(data_bus[0]),       // 칩 밖으로 나가는 실제 물리적 핀 (inout)
        .A(data_out[0]),     // 코어에서 패드로 나가는 출력 데이터
        .Y(data_in[0]),     // 패드에서 코어로 들어오는 입력 데이터
        .OE(inout_sw_int),       // 1일 때 출력 활성화 (active high)
        .VDD(VDD), 
        .VSS(VSS)
    );

    PBCT4 u_pad_data_bus1 (
        .PAD(data_bus[1]),       // 칩 밖으로 나가는 실제 물리적 핀 (inout)
        .A(data_out[1]),     // 코어에서 패드로 나가는 출력 데이터
        .Y(data_in[1]),     // 패드에서 코어로 들어오는 입력 데이터
        .OE(inout_sw_int),       // 1일 때 출력 활성화 (active high)
        .VDD(VDD), 
        .VSS(VSS)
    );

    PBCT4 u_pad_data_bus2 (
        .PAD(data_bus[2]),       // 칩 밖으로 나가는 실제 물리적 핀 (inout)
        .A(data_out[2]),     // 코어에서 패드로 나가는 출력 데이터
        .Y(data_in[2]),     // 패드에서 코어로 들어오는 입력 데이터
        .OE(inout_sw_int),       // 1일 때 출력 활성화 (active high)
        .VDD(VDD), 
        .VSS(VSS)
    );

    PBCT4 u_pad_data_bus3 (
        .PAD(data_bus[3]),       // 칩 밖으로 나가는 실제 물리적 핀 (inout)
        .A(data_out[3]),     // 코어에서 패드로 나가는 출력 데이터
        .Y(data_in[3]),     // 패드에서 코어로 들어오는 입력 데이터
        .OE(inout_sw_int),       // 1일 때 출력 활성화 (active high)
        .VDD(VDD), 
        .VSS(VSS)
    );

    PBCT4 u_pad_data_bus4 (
        .PAD(data_bus[4]),       // 칩 밖으로 나가는 실제 물리적 핀 (inout)
        .A(data_out[4]),     // 코어에서 패드로 나가는 출력 데이터
        .Y(data_in[4]),     // 패드에서 코어로 들어오는 입력 데이터
        .OE(inout_sw_int),       // 1일 때 출력 활성화 (active high)
        .VDD(VDD), 
        .VSS(VSS)
    );

    PBCT4 u_pad_data_bus5 (
        .PAD(data_bus[5]),       // 칩 밖으로 나가는 실제 물리적 핀 (inout)
        .A(data_out[5]),     // 코어에서 패드로 나가는 출력 데이터
        .Y(data_in[5]),     // 패드에서 코어로 들어오는 입력 데이터
        .OE(inout_sw_int),       // 1일 때 출력 활성화 (active high)
        .VDD(VDD), 
        .VSS(VSS)
    );

    PBCT4 u_pad_data_bus6 (
        .PAD(data_bus[6]),       // 칩 밖으로 나가는 실제 물리적 핀 (inout)
        .A(data_out[6]),     // 코어에서 패드로 나가는 출력 데이터
        .Y(data_in[6]),     // 패드에서 코어로 들어오는 입력 데이터
        .OE(inout_sw_int),       // 1일 때 출력 활성화 (active high)
        .VDD(VDD), 
        .VSS(VSS)
    );

    PBCT4 u_pad_data_bus7 (
        .PAD(data_bus[7]),       // 칩 밖으로 나가는 실제 물리적 핀 (inout)
        .A(data_out[7]),     // 코어에서 패드로 나가는 출력 데이터
        .Y(data_in[7]),     // 패드에서 코어로 들어오는 입력 데이터
        .OE(inout_sw_int),       // 1일 때 출력 활성화 (active high)
        .VDD(VDD), 
        .VSS(VSS)
    );

    PBCT4 u_pad_data_bus8 (
        .PAD(data_bus[8]),       // 칩 밖으로 나가는 실제 물리적 핀 (inout)
        .A(data_out[8]),     // 코어에서 패드로 나가는 출력 데이터
        .Y(data_in[8]),     // 패드에서 코어로 들어오는 입력 데이터
        .OE(inout_sw_int),       // 1일 때 출력 활성화 (active high)
        .VDD(VDD), 
        .VSS(VSS)
    );

    PBCT4 u_pad_data_bus9 (
        .PAD(data_bus[9]),       // 칩 밖으로 나가는 실제 물리적 핀 (inout)
        .A(data_out[9]),     // 코어에서 패드로 나가는 출력 데이터
        .Y(data_in[9]),     // 패드에서 코어로 들어오는 입력 데이터
        .OE(inout_sw_int),       // 1일 때 출력 활성화 (active high)
        .VDD(VDD), 
        .VSS(VSS)
    );

    PBCT4 u_pad_data_bus10 (
        .PAD(data_bus[10]),      // 칩 밖으로 나가는 실제 물리적 핀 (inout)
        .A(data_out[10]),    // 코어에서 패드로 나가는 출력 데이터
        .Y(data_in[10]),    // 패드에서 코어로 들어오는 입력 데이터
        .OE(inout_sw_int),       // 1일 때 출력 활성화 (active high)
        .VDD(VDD), 
        .VSS(VSS)
    );

    PBCT4 u_pad_data_bus11 (
        .PAD(data_bus[11]),      // 칩 밖으로 나가는 실제 물리적 핀 (inout)
        .A(data_out[11]),    // 코어에서 패드로 나가는 출력 데이터
        .Y(data_in[11]),    // 패드에서 코어로 들어오는 입력 데이터
        .OE(inout_sw_int),       // 1일 때 출력 활성화 (active high)
        .VDD(VDD), 
        .VSS(VSS)
    );

    PIC u_pad_rst_n (
        .PAD (rst_n),         
        .Y   (rst_n_int),   
        .VDD (VDD),
        .VSS (VSS)
    );
    
    PIC u_pad_clk (
        .PAD (clk),         
        .Y   (clk_int),   
        .VDD (VDD),
        .VSS (VSS)
    );
    
    PVDD u_pad_vdd ( 
        .VDD (VDD),
        .VSS (VSS)
    );
    PVSS u_pad_vss ( 
        .VDD (VDD),
        .VSS (VSS)
    );  

endmodule
