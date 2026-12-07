// GPIO agent: RUN 스위치를 바꾸고(set_run), GPIO_OUT 값이 바뀔 때마다 결과를 보고
class gpio_item extends uvm_sequence_item;
    bit [11:0] value;
    int        fid, cls;
    longint    t;
    `uvm_object_utils(gpio_item)
    function new(string name = "gpio_item"); super.new(name); endfunction
endclass

class gpio_monitor extends uvm_monitor;
    `uvm_component_utils(gpio_monitor)
    virtual gpio_if vif;
    uvm_analysis_port #(gpio_item) ap;
    function new(string name, uvm_component parent); super.new(name, parent); ap = new("ap", this); endfunction
    function void build_phase(uvm_phase phase);
        if (!uvm_config_db #(virtual gpio_if)::get(this, "", "gpio_vif", vif))
            `uvm_fatal("NOVIF", "gpio_vif missing")
    endfunction
    task run_phase(uvm_phase phase);
        logic [11:0] last = '0;
        gpio_item it;
        forever begin
            @(posedge vif.clk);
            if (vif.out !== last) begin
                last = vif.out;
                it = gpio_item::type_id::create("out");
                it.value = vif.out;
                it.fid = vif.out[11:4];
                it.cls = vif.out[3:0];
                it.t = $time;
                ap.write(it);
            end
        end
    endtask
endclass

class gpio_agent extends uvm_agent;
    `uvm_component_utils(gpio_agent)
    gpio_monitor mon;
    virtual gpio_if vif;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void build_phase(uvm_phase phase);
        mon = gpio_monitor::type_id::create("mon", this);
        if (!uvm_config_db #(virtual gpio_if)::get(this, "", "gpio_vif", vif))
            `uvm_fatal("NOVIF", "gpio_vif missing")
    endfunction
    function void set_run(bit run);
        vif.in = {11'b0, run};
    endfunction
endclass
