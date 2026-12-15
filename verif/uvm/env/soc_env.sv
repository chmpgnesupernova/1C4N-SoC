class soc_env extends uvm_env;
    `uvm_component_utils(soc_env)
    cam_agent      cam;
    gpio_agent     gpio;
    bus_monitor    bmon;
    soc_scoreboard sb;
    soc_coverage   cov;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void build_phase(uvm_phase phase);
        cam  = cam_agent::type_id::create("cam", this);
        gpio = gpio_agent::type_id::create("gpio", this);
        bmon = bus_monitor::type_id::create("bmon", this);
        sb   = soc_scoreboard::type_id::create("sb", this);
        cov  = soc_coverage::type_id::create("cov", this);
    endfunction
    function void connect_phase(uvm_phase phase);
        bmon.ap.connect(sb.acc_imp);
        gpio.mon.ap.connect(sb.out_imp);
        gpio.mon.ap.connect(cov.out_imp);
        cam.mon.ap.connect(sb.cam_imp);
        cam.drv.ap.connect(cov.cam_imp);
    endfunction
endclass
