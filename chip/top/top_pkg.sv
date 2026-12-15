package top_pkg;
  // Base parameter
  localparam INT_WIDTH = 12;
  localparam REG_ADDR = 4;
  //localparam REG_WORD = 2 ** REG_ADDR;
  localparam MEM_ADDR = 10;
  localparam SRAM_WORD =  2 ** MEM_ADDR;


  // IMM Type
  
  typedef enum logic [3:0] {  // 아래는 어셈블리어 문법
    ADD     = 4'b0000,        // ADD  Rd, Rs            Add Rs to Rd.
    SUB     = 4'b0001,        // SUB  Rd, Rs            Subtract Rs from Rd.
    LW      = 4'b0010,        // LW   Rd, Rs            Read the data from the SRAM based on the address in Rs, and load it in Rd.
    SW      = 4'b0011,        // SW   Rd, Rs            Read the data from Rd, and store it memory from the SRAM based on the address in Rs.
       
    BNEZ    = 4'b0100,        // BNEZ Rd, Rs            If Rd != '0, jump to the address in Rs. 
    ADDI    = 4'b0101,        // ADDI Rd, Imm4          Add zero-extended Imm4 (0-15) to Rd.
    SRAI    = 4'b0110,        // SRAI Rd                Shift right the register data to 1 bit for the quantization.
    LIM     = 4'b0111,        // LIM Immidiate          Move the 8 bits Immidiate (00_Immidiate_00) to x10 for storing base data address.


    MAT     = 4'b1000,
    SYS     = 4'b1001,        // RETI, EI, DI, WFI (funct in [7:4])
    HALT    = 4'b1111
  } opcode_imm_t;
 
  // 1xx: matrix load/store. Bit 1 selects store, 011 is reserved.
  typedef enum logic [2:0] {
    MADD    = 3'b000,           // MADD                 Add matrix set for x1 ~ x4 and matrix set for x5 ~ x8, and update to x1 ~ x4.
    MSUB    = 3'b001,           // MSUB                 Subtract matrix set for x1 ~ x4 and matrix set for x5 ~ x8, and update to x1 ~ x4.
    MMULSW  = 3'b010,           // MMULSW  Rs           Mutiply matrix set for x1 ~ x4 and matrix set for x5 ~ x8, and store each elements for Rs base address.
    MLWX1   = 3'b101,           // MLWX1   Rs           Load matrix set for x1 ~ x4 from the SRAM address in Rs.

    MLWX2   = 3'b100,           // MLWX2,  Rs           Load matrix set for x5 ~ x8 from the SRAM address in Rs.
    MSWX1   = 3'b110,           // MSWX1   Rs           Store matrix set for Rd to the address in Rs.
    MSWX2   = 3'b111            // MSWX2   Rs           Store matrix set for Rd to the address in Rs.
  } mat_funct_t;

  // opcode 9 system instructions. [7:4] funct, [3:0] reserved 0000.
  typedef enum logic [3:0] {
    RETI    = 4'b0000,          // PC <- ira, IE <- 1
    EI      = 4'b0001,          // IE <- 1
    DI      = 4'b0010,          // IE <- 0
    WFI     = 4'b0011           // stall until irq = 1
  } sys_funct_t;


  typedef enum logic [2:0]{
        R_ADD = 3'b000,
        R_SUB = 3'b001,
        R_LW = 3'b010,
        R_SW = 3'b011,

        R_BENZ = 3'b100,
        R_ADDI = 3'b101,
        R_SRAL = 3'b110,
        R_LIM = 3'b111
    } general_op_t;

    typedef enum logic {
        GENERAL = 1'b0,
        SPEC    = 1'b1
    } op_type_t;

  typedef logic [INT_WIDTH-1:0] bus_t;   // intruction & memory data for INT12
  typedef logic [MEM_ADDR-1:0]  sram_addr_t;    // sram address for 1.5 KB

endpackage : top_pkg
