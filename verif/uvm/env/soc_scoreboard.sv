// Scoreboard: 받아들여진 프레임(bus_monitor)마다 기준 모델로 클래스를 예측하고,
// GPIO_OUT (frame_id, class) 와 frame_id 로 맞춰 비교한다.
`uvm_analysis_imp_decl(_acc)
`uvm_analysis_imp_decl(_out)
`uvm_analysis_imp_decl(_cam)
class soc_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(soc_scoreboard)
    uvm_analysis_imp_acc #(accepted_frame, soc_scoreboard) acc_imp;
    uvm_analysis_imp_out #(gpio_item, soc_scoreboard)      out_imp;
    uvm_analysis_imp_cam #(cam_item, soc_scoreboard)       cam_imp;
    int expected [int];             // frame_id -> 예측 클래스
    int n_cam = 0, n_acc = 0, n_out = 0, n_match = 0, n_err = 0, last_fid = -1;
    function new(string name, uvm_component parent);
        super.new(name, parent);
        acc_imp = new("acc_imp", this);
        out_imp = new("out_imp", this);
        cam_imp = new("cam_imp", this);
    endfunction
    function void write_cam(cam_item t); n_cam++; endfunction
    function void write_acc(accepted_frame t);
        expected[t.fid & 8'hFF] = soc_ref_model::predict(t.words);
        n_acc++;
        `uvm_info("SB", $sformatf("accepted frame fid %0d -> predicted class %0d", t.fid, expected[t.fid & 8'hFF]), UVM_MEDIUM)
    endfunction
    function void write_out(gpio_item t);
        n_out++;
        if (!expected.exists(t.fid)) begin
            n_err++;
            `uvm_error("SB", $sformatf("GPIO_OUT %03h: frame_id %0d was never accepted", t.value, t.fid))
        end else if (expected[t.fid] != t.cls) begin
            n_err++;
            `uvm_error("SB", $sformatf("frame_id %0d: class %0d, expected %0d", t.fid, t.cls, expected[t.fid]))
        end else begin
            n_match++;
            `uvm_info("SB", $sformatf("frame_id %0d class %0d OK", t.fid, t.cls), UVM_LOW)
        end
        if (t.fid != ((last_fid + 1) & 8'hFF))
            `uvm_info("SB", $sformatf("frame_id %0d after %0d (frames lost in pipeline)", t.fid, last_fid), UVM_LOW)
        last_fid = t.fid;
    endfunction
    function void report_phase(uvm_phase phase);
        `uvm_info("SB", $sformatf("camera frames %0d, accepted %0d, outputs %0d, matched %0d, errors %0d",
                                  n_cam, n_acc, n_out, n_match, n_err), UVM_NONE)
        if (n_out == 0) `uvm_error("SB", "no output at all")
        // 마지막 1-2 프레임은 처리 중일 수 있다
        if (n_acc - n_out > 2) `uvm_error("SB", $sformatf("%0d accepted frames without output", n_acc - n_out))
    endfunction
endclass
