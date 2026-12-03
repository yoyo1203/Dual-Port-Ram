class dual_port_ram_driver extends uvm_driver #(dual_port_ram_transaction);
    virtual dual_port_ram_if vif;
    dual_port_ram_config cfg;

    `uvm_component_utils(dual_port_ram_driver)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(dual_port_ram_config)::get(this, "", "config", cfg))
            `uvm_fatal("NOCONFIG", "Configuration not found")
        vif = cfg.vif;
    endfunction

    virtual task run_phase(uvm_phase phase);
        reset_signals();
        forever begin
            seq_item_port.get_next_item(req);
            drive_transaction(req);
            seq_item_port.item_done();
        end
    endtask

    task reset_signals();
        vif.driver_cb.porta_cs_n <= 1;
        vif.driver_cb.porta_ale_n <= 1;
        vif.driver_cb.porta_rd_n <= 1;
        vif.driver_cb.porta_wr_n <= 1;
        vif.driver_cb.portb_cs_n <= 1;
        vif.driver_cb.portb_ale_n <= 1;
        vif.driver_cb.portb_rd_n <= 1;
        vif.driver_cb.portb_wr_n <= 1;
        vif.driver_cb.porta_ad <= 8'bz;
        vif.driver_cb.portb_ad <= 8'bz;
        vif.driver_cb.sleep_mode <= 0;
        vif.driver_cb.retention_mode <= 0;
    endtask

    task drive_transaction(dual_port_ram_transaction trans);
        if (trans.dual_collision_write) begin
            drive_dual_write_collision(trans);
        end
        else if (trans.port_sel == 0) begin // Port A
            drive_port_a(trans);
        end else begin // Port B
            drive_port_b(trans);
        end
        // Wait between transactions
        repeat(trans.delay) @(vif.driver_cb);
    endtask

    // Overlap same-address write strobes on both ports so RTL asserts write_collision / collision_detect.
    task drive_dual_write_collision(dual_port_ram_transaction trans);
        vif.driver_cb.porta_rd_n <= 1;
        vif.driver_cb.portb_rd_n <= 1;
        // Address phase (same cycle): latch identical addr into addr_a_q / addr_b_q
        vif.driver_cb.porta_cs_n <= 0;
        vif.driver_cb.porta_ale_n <= 0;
        vif.driver_cb.porta_ad <= trans.address;
        vif.driver_cb.portb_cs_n <= 0;
        vif.driver_cb.portb_ale_n <= 0;
        vif.driver_cb.portb_ad <= trans.address;
        @(vif.driver_cb);

        // Write phase: both wr_n asserted — combinational write_collision if addr_q match
        vif.driver_cb.porta_ale_n <= 1;
        vif.driver_cb.portb_ale_n <= 1;
        vif.driver_cb.porta_wr_n <= 0;
        vif.driver_cb.portb_wr_n <= 0;
        vif.driver_cb.porta_ad <= trans.data;
        vif.driver_cb.portb_ad <= trans.data_b;
        @(vif.driver_cb);

        vif.driver_cb.porta_wr_n <= 1;
        vif.driver_cb.portb_wr_n <= 1;
        @(vif.driver_cb);

        vif.driver_cb.porta_cs_n <= 1;
        vif.driver_cb.portb_cs_n <= 1;
        vif.driver_cb.porta_ad <= 8'bz;
        vif.driver_cb.portb_ad <= 8'bz;
    endtask

    task drive_port_a(dual_port_ram_transaction trans);
        // Address phase
        vif.driver_cb.porta_cs_n <= 0;
        vif.driver_cb.porta_ale_n <= 0;
        vif.driver_cb.porta_ad <= trans.address;
        @(vif.driver_cb);

        // Data phase
        vif.driver_cb.porta_ale_n <= 1;
        if (trans.is_write) begin
            vif.driver_cb.porta_wr_n <= 0;
            vif.driver_cb.porta_ad <= trans.data;
            @(vif.driver_cb);
            vif.driver_cb.porta_wr_n <= 1;
        end else begin
            vif.driver_cb.porta_rd_n <= 0;
            vif.driver_cb.porta_ad <= 8'bz;
            @(vif.driver_cb);
            @(vif.driver_cb); // Wait for data
            vif.driver_cb.porta_rd_n <= 1;
        end

        // Deassert CS
        vif.driver_cb.porta_cs_n <= 1;
        vif.driver_cb.porta_ad <= 8'bz;
    endtask

    task drive_port_b(dual_port_ram_transaction trans);
        // Address phase
        vif.driver_cb.portb_cs_n <= 0;
        vif.driver_cb.portb_ale_n <= 0;
        vif.driver_cb.portb_ad <= trans.address;
        @(vif.driver_cb);
        // Data phase
        vif.driver_cb.portb_ale_n <= 1;
        if (trans.is_write) begin
            vif.driver_cb.portb_wr_n <= 0;
            vif.driver_cb.portb_ad <= trans.data;
            @(vif.driver_cb);
            vif.driver_cb.portb_wr_n <= 1;
        end else begin
            vif.driver_cb.portb_rd_n <= 0;
            vif.driver_cb.portb_ad <= 8'bz;
            @(vif.driver_cb);
            @(vif.driver_cb);
            vif.driver_cb.portb_rd_n <= 1;
        end

        vif.driver_cb.portb_cs_n <= 1;
        vif.driver_cb.portb_ad <= 8'bz;
    endtask
endclass

