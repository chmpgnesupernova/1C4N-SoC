package cpu_pkg;
    typedef enum logic [1:0] {  
        PC_4 = 2'b00,
        PC_TARGET = 2'b01,
        PC_STOP = 2'b10
    } branch_t;

    typedef enum logic [1:0] { 
        ALU_V = 2'b00,
        MEM_V = 2'b01,
        IMM_V = 2'b10,
        SLL_V = 2'b11
    } result_reg_t;
    
endpackage