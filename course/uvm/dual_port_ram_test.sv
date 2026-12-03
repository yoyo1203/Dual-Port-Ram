
class dual_port_ram_base_test extends uvm_test;
    dual_port_ram_env env;
    virtual dual_port_ram_if vif;

    `uvm_component_utils(dual_port_ram_base_test)

    function new(string name = "dual_port_ram_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = dual_port_ram_env::type_id::create("env", this);

        // Get virtual interface
        if (!uvm_config_db#(virtual dual_port_ram_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Virtual interface not found")
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_test_sequences();
        #1000; // Additional delay for completion
        phase.drop_objection(this);
    endtask

    virtual task run_test_sequences();
        // Base class - to be overridden
    endtask

    // Directed tests that do not aim for functional coverage can skip the threshold check.
    virtual function bit skip_end_coverage_check();
        return 0;
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        if (skip_end_coverage_check())
            return;
        // Check coverage at end of test
        if (env.coverage.dual_port_ram_cg.get_coverage() < 90.0) begin
            `uvm_error("COVERAGE", "Functional coverage below 90% target")
        end else begin
            `uvm_info("COVERAGE", "Functional coverage PASSED (>=90%)", UVM_LOW)
        end
    endfunction
endclass

// Random Test
class random_test extends dual_port_ram_base_test;
    `uvm_component_utils(random_test)

    function new(string name = "random_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_sequences();
        random_sequence seq = random_sequence::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass

// Directed Test for Corner Cases
class directed_test extends dual_port_ram_base_test;
    `uvm_component_utils(directed_test)

    function new(string name = "directed_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_sequences();
        directed_sequence seq = directed_sequence::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass

// Overlapping dual-port writes to hit RTL write_collision / collision_detect (see driver dual path).
class collision_test extends dual_port_ram_base_test;
    `uvm_component_utils(collision_test)

    function new(string name = "collision_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function bit skip_end_coverage_check();
        return 1;
    endfunction

    task run_test_sequences();
        collision_write_sequence seq = collision_write_sequence::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass


