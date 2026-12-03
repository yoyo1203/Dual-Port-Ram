class dual_port_ram_monitor extends uvm_monitor;
    virtual dual_port_ram_if vif;
    dual_port_ram_config cfg;

    uvm_analysis_port #(dual_port_ram_transaction) item_collected_port;

    `uvm_component_utils(dual_port_ram_monitor)

    function new(string name, uvm_component parent);
        super.new(name, parent);
        item_collected_port = new("item_collected_port", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(dual_port_ram_config)::get(this, "", "config", cfg))
            `uvm_fatal("NOCONFIG", "Configuration not found")
        vif = cfg.vif;
    endfunction

    virtual task run_phase(uvm_phase phase);
        dual_port_ram_transaction trans_collected;
        logic [7:0] captured_addr_a = 0, captured_addr_b = 0;
        int cycles_since_last_tx = 0;
        bit tx_seen_this_cycle;

        forever begin
            @(vif.monitor_cb);
            tx_seen_this_cycle = 0;

            // Monitor Port A
            if (!vif.porta_cs_n) begin
                if (!vif.porta_ale_n) begin
                    captured_addr_a = vif.porta_ad;
                end
                else if (!vif.porta_wr_n) begin
                    trans_collected = dual_port_ram_transaction::type_id::create("trans_collected");
                    trans_collected.port_sel = 0;
                    trans_collected.address = captured_addr_a;
                    trans_collected.data = vif.porta_ad;
                    trans_collected.is_write = 1;
                    trans_collected.collision_detected = vif.collision_detect;
                    trans_collected.delay = (cycles_since_last_tx > 5) ? 5 : cycles_since_last_tx;
                    item_collected_port.write(trans_collected);
                    tx_seen_this_cycle = 1;
                end
                else if (!vif.porta_rd_n) begin
                    // Wait for valid read data
                    @(vif.monitor_cb);
                    trans_collected = dual_port_ram_transaction::type_id::create("trans_collected");
                    trans_collected.port_sel = 0;
                    trans_collected.address = captured_addr_a;
                    trans_collected.read_data = vif.porta_ad;
                    trans_collected.is_write = 0;
                    trans_collected.collision_detected = vif.collision_detect;
                    trans_collected.delay = (cycles_since_last_tx > 5) ? 5 : cycles_since_last_tx;
                    item_collected_port.write(trans_collected);
                    tx_seen_this_cycle = 1;
                end
            end

            // Monitor Port B
            if (!vif.portb_cs_n) begin
                if (!vif.portb_ale_n) begin
                    captured_addr_b = vif.portb_ad;
                end
                else if (!vif.portb_wr_n) begin
                    trans_collected = dual_port_ram_transaction::type_id::create("trans_collected");
                    trans_collected.port_sel = 1;
                    trans_collected.address = captured_addr_b;
                    trans_collected.data = vif.portb_ad;
                    trans_collected.is_write = 1;
                    trans_collected.collision_detected = vif.collision_detect;
                    trans_collected.delay = (cycles_since_last_tx > 5) ? 5 : cycles_since_last_tx;
                    item_collected_port.write(trans_collected);
                    tx_seen_this_cycle = 1;
                end
                else if (!vif.portb_rd_n) begin
                    @(vif.monitor_cb);
                    trans_collected = dual_port_ram_transaction::type_id::create("trans_collected");
                    trans_collected.port_sel = 1;
                    trans_collected.address = captured_addr_b;
                    trans_collected.read_data = vif.portb_ad;
                    trans_collected.is_write = 0;
                    trans_collected.collision_detected = vif.collision_detect;
                    trans_collected.delay = (cycles_since_last_tx > 5) ? 5 : cycles_since_last_tx;
                    item_collected_port.write(trans_collected);
                    tx_seen_this_cycle = 1;
                end
            end
            if (tx_seen_this_cycle)
                cycles_since_last_tx = 0;
            else
                cycles_since_last_tx++;
        end
        endtask
        endclass

