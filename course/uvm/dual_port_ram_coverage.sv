class dual_port_ram_coverage extends uvm_component;
    dual_port_ram_transaction trans;
    uvm_analysis_imp #(dual_port_ram_transaction, dual_port_ram_coverage) analysis_imp;

    covergroup dual_port_ram_cg;
        address_cp: coverpoint trans.address {
            bins low_addr = {[0:63]};
            bins mid_addr = {[64:191]};
            bins high_addr = {[192:255]};
            bins power_of_two[] = {1,2,4,8,16,32,64,128};
            bins edge_addr[] = {0, 255};
        }

        // Data values are meaningful for writes in this monitor model.
        data_cp: coverpoint trans.data iff (trans.is_write) {
            bins zero = {0};
            bins ones = {255};
            bins walking_ones[] = {1,2,4,8,16,32,64,128};
            bins walking_zeros[] = {254,253,251,247,239,223,191,127};
            bins alternating[] = {85, 170};
        }

        op_type_cp: coverpoint trans.is_write {
            bins write = {1};
            bins read = {0};
        }

        port_cp: coverpoint trans.port_sel {
            bins port_a = {0};
            bins port_b = {1};
        }

        collision_cp: coverpoint trans.collision_detected {
            bins no_collision = {0};
            bins collision = {1};
        }

        delay_cp: coverpoint trans.delay {
            bins zero_delay = {0};
            bins short_delay = {[1:2]};
            bins long_delay = {[3:5]};
        }

        port_op_cross: cross port_cp, op_type_cp;
        addr_port_cross: cross address_cp, port_cp;
        collision_scenario: cross port_cp, op_type_cp, collision_cp {
            // Collision is expected only for write operations.
            ignore_bins read_collision = binsof(op_type_cp.read) && binsof(collision_cp.collision);
        }

        fsm_coverage: coverpoint trans.delay {
            bins idle = {0};
            bins processing = {[1:3]};
            bins busy = {[4:5]};
        }
    endgroup

    `uvm_component_utils(dual_port_ram_coverage)

    function new(string name, uvm_component parent);
        super.new(name, parent);
        analysis_imp = new("analysis_imp", this);
        dual_port_ram_cg = new();
    endfunction

    function void write(dual_port_ram_transaction t);
        trans = t;
        dual_port_ram_cg.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        real coverage_percentage;
        super.report_phase(phase);
        coverage_percentage = dual_port_ram_cg.get_coverage();
        `uvm_info("COVERAGE",
            $sformatf("Functional Coverage: %.2f%%", coverage_percentage), UVM_MEDIUM)

        if (coverage_percentage < 90.0) begin
            `uvm_warning("COVERAGE", "Coverage below 90% target!")
        end
    endfunction
endclass


