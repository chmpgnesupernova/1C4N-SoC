// UVM 환경 확인용 최소 test (CI uvm job 의 첫 단계)
`include "uvm_macros.svh"
module hello_uvm;
    import uvm_pkg::*;
    class hello_test extends uvm_test;
        `uvm_component_utils(hello_test)
        function new(string name, uvm_component parent); super.new(name, parent); endfunction
        task run_phase(uvm_phase phase);
            phase.raise_objection(this);
            `uvm_info("HELLO", "UVM runs on Verilator", UVM_LOW)
            #10;
            phase.drop_objection(this);
        endtask
    endclass
    initial run_test("hello_test");
endmodule
