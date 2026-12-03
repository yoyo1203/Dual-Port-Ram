class dual_port_ram_env extends uvm_env;
    dual_port_ram_agent agent;
    dual_port_ram_scoreboard scoreboard;
    dual_port_ram_coverage coverage;
    dual_port_ram_config cfg;

    `uvm_component_utils(dual_port_ram_env)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        cfg = dual_port_ram_config::type_id::create("cfg");
        if (!uvm_config_db#(virtual dual_port_ram_if)::get(this, "", "vif", cfg.vif))
            `uvm_fatal("NOVIF", "Virtual interface not found")

        uvm_config_db#(dual_port_ram_config)::set(this, "*", "config", cfg);

        agent = dual_port_ram_agent::type_id::create("agent", this);
        scoreboard = dual_port_ram_scoreboard::type_id::create("scoreboard", this);
        coverage = dual_port_ram_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.monitor.item_collected_port.connect(scoreboard.item_export);
        agent.monitor.item_collected_port.connect(coverage.analysis_imp);
    endfunction
endclass

