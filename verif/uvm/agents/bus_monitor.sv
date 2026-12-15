// 수동 버스 감시: DMA 가 Shared RAM 에 옮긴 프레임 = Host 가 받아들인 프레임.
// Host Firmware 는 DMA 완료 순서대로 frame_id 를 매기므로, 완료 순서가 곧 frame_id 다.
class accepted_frame extends uvm_sequence_item;
    bit [7:0] words [128];
    int fid;
    `uvm_object_utils(accepted_frame)
    function new(string name = "accepted_frame"); super.new(name); endfunction
endclass

class bus_monitor extends uvm_monitor;
    `uvm_component_utils(bus_monitor)
    virtual bus_if vif;
    uvm_analysis_port #(accepted_frame) ap;
    function new(string name, uvm_component parent); super.new(name, parent); ap = new("ap", this); endfunction
    function void build_phase(uvm_phase phase);
        if (!uvm_config_db #(virtual bus_if)::get(this, "", "bus_vif", vif))
            `uvm_fatal("NOVIF", "bus_vif missing")
    endfunction
    task run_phase(uvm_phase phase);
        accepted_frame f;
        int n = 0, fid = 0;
        f = accepted_frame::type_id::create("acc");
        forever begin
            @(posedge vif.clk);
            if (vif.dma_wr && n < 128) begin f.words[n] = vif.dma_data[7:0]; n++; end
            if (vif.dma_done) begin
                if (n != 128) `uvm_error("BUSMON", $sformatf("DMA done after %0d words", n))
                f.fid = fid++;
                ap.write(f);
                f = accepted_frame::type_id::create("acc");
                n = 0;
            end
        end
    endtask
endclass
