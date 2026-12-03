class dual_port_ram_agent extends uvm_agent;
    dual_port_ram_sequencer sequencer;
    dual_port_ram_driver driver;
    dual_port_ram_monitor monitor;
    dual_port_ram_config cfg;

    `uvm_component_utils(dual_port_ram_agent)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(dual_port_ram_config)::get(this, "", "config", cfg))
            `uvm_fatal("NOCONFIG", "dual_port_ram_config not found for agent")

        monitor = dual_port_ram_monitor::type_id::create("monitor", this);

        if (cfg.is_active == UVM_ACTIVE) begin
            sequencer = dual_port_ram_sequencer::type_id::create("sequencer", this);
            driver = dual_port_ram_driver::type_id::create("driver", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        if (cfg.is_active == UVM_ACTIVE) begin
            driver.seq_item_port.connect(sequencer.seq_item_export);
        end
    endfunction
endclass
