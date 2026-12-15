// CPU (CORE) concurrent assertions
module cpu_sva (
    input logic       clk, rst_n,
    input logic       instr_en, take_irq, IE, is_di, is_ei,
    input logic [9:0] sram_addr,
    input logic [11:0] instr,
    input logic [8:0] PC
);
    // Interrupts only at an instruction boundary, always to 0x004, then IE = 0
    a_irq_boundary: assert property (@(posedge clk) disable iff (!rst_n) take_irq |-> instr_en);
    a_irq_vector:   assert property (@(posedge clk) disable iff (!rst_n) take_irq |-> sram_addr == 10'h004);
    a_irq_ie_off:   assert property (@(posedge clk) disable iff (!rst_n) take_irq |=> !IE);
    // DI closes interrupts immediately, EI opens them (if no entry in that cycle)
    a_di:           assert property (@(posedge clk) disable iff (!rst_n) instr_en && is_di |=> !IE);
    a_ei:           assert property (@(posedge clk) disable iff (!rst_n) instr_en && is_ei && !take_irq |=> IE);
    // HALT and reserved opcodes: instruction and PC stay put
    a_halt:         assert property (@(posedge clk) disable iff (!rst_n) instr[11:8] >= 4'hA |=> $stable(instr) && $stable(PC));
endmodule
