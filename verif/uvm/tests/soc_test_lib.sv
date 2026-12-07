// 시험들. 공통: 부팅을 기다린 뒤 sequence 실행, 마지막 프레임 처리 시간만큼 더 기다림
class soc_base_test extends uvm_test;
    `uvm_component_utils(soc_base_test)
    soc_env env;
    int n_frames = 8;
    int unsigned gap_min = 45000, gap_max = 60000;
    int noise_pct = 0;
    int short_pct = 0;
    int drain = 120000;
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void build_phase(uvm_phase phase);
        env = soc_env::type_id::create("env", this);
    endfunction
    virtual task stimulus(uvm_phase phase);
        soc_frame_seq seq = soc_frame_seq::type_id::create("seq");
        seq.n = n_frames; seq.gap_min = gap_min; seq.gap_max = gap_max; seq.noise_pct = noise_pct; seq.short_pct = short_pct;
        seq.start(env.cam.sqr);
    endtask
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        env.gpio.set_run(1);
        #(25000 * 65ns);                // 부팅 (POST + 복사)
        stimulus(phase);
        #(drain * 65ns);
        phase.drop_objection(this);
    endtask
endclass

// 무작위 간격(짧은 간격 포함)과 무작위 패턴: DMA OVF, Host 버림이 섞인다
class soc_stress_test extends soc_base_test;
    `uvm_component_utils(soc_stress_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
        n_frames = 20; gap_min = 1000; gap_max = 50000; noise_pct = 20; short_pct = 30;
    endfunction
endclass

// RUN 스위치: 꺼진 동안 들어온 프레임은 하나만 대기하고 나머지는 버린다
class soc_run_test extends soc_base_test;
    `uvm_component_utils(soc_run_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task stimulus(uvm_phase phase);
        soc_frame_seq seq = soc_frame_seq::type_id::create("seq");
        env.gpio.set_run(0);
        seq.n = 3; seq.gap_min = 5000; seq.gap_max = 8000;
        seq.start(env.cam.sqr);
        #(20000 * 65ns);
        env.gpio.set_run(1);
        seq = soc_frame_seq::type_id::create("seq2");
        seq.n = 3;
        seq.start(env.cam.sqr);
    endtask
endclass
