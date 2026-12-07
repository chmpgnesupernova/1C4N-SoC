// 프레임 sequence: 데이터셋 이미지 또는 무작위 패턴, 간격은 제약 범위 안에서 무작위
class soc_frame_seq extends uvm_sequence #(cam_item);
    `uvm_object_utils(soc_frame_seq)
    int n = 4;
    int unsigned gap_min = 45000, gap_max = 60000;
    int noise_pct = 0;               // 무작위 패턴 프레임 비율 (%)
    int short_pct = 0;               // 짧은 간격(200-1000) 비율 (%), DMA OVF 를 노림
    function new(string name = "soc_frame_seq"); super.new(name); endfunction
    task body();
        cam_item it;
        for (int i = 0; i < n; i++) begin
            it = cam_item::type_id::create($sformatf("frame%0d", i));
            start_item(it);
            if ($urandom_range(99) < short_pct) begin
                if (!it.randomize() with { gap inside {[200 : 1000]}; })
                    `uvm_fatal("SEQ", "randomize failed")
            end else if (!it.randomize() with { gap inside {[gap_min : gap_max]}; })
                `uvm_fatal("SEQ", "randomize failed")
            if ($urandom_range(99) >= noise_pct) begin
                it.img = $urandom_range(N_IMG_DATA - 1);
                it.label = g_labels[it.img];
                for (int w = 0; w < 128; w++) it.words[w] = g_frames[it.img * 128 + w];
            end
            `uvm_info("SEQ", it.convert2string(), UVM_MEDIUM)
            finish_item(it);
        end
    endtask
endclass
