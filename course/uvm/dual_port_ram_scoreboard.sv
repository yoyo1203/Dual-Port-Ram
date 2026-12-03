class dual_port_ram_scoreboard extends uvm_scoreboard;
    uvm_analysis_export #(dual_port_ram_transaction) item_export;
    uvm_tlm_analysis_fifo #(dual_port_ram_transaction) item_fifo;

    bit [7:0] reference_memory [256];
    int write_count, read_count, collision_count;
    int error_count;

    `uvm_component_utils(dual_port_ram_scoreboard)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        item_export = new("item_export", this);
        item_fifo = new("item_fifo", this);

        // Initialize reference memory
        foreach(reference_memory[i])
            reference_memory[i] = 8'h00;
    endfunction

    function void connect_phase(uvm_phase phase);
        item_export.connect(item_fifo.analysis_export);
    endfunction

    task run_phase(uvm_phase phase);
        dual_port_ram_transaction trans;
        forever begin
            item_fifo.get(trans);
            process_transaction(trans);
        end
    endtask

    task process_transaction(dual_port_ram_transaction trans);
        if (trans.collision_detected) begin
            collision_count++;
            `uvm_info("SCOREBOARD", $sformatf("Collision detected at addr=%0h",
                     trans.address), UVM_HIGH)
        end
        else if (trans.is_write) begin
            reference_memory[trans.address] = trans.data;
            write_count++;
            `uvm_info("SCOREBOARD",
                $sformatf("Write: Port=%s, Addr=%0h, Data=%0h",
                trans.port_sel ? "B" : "A", trans.address, trans.data), UVM_HIGH)
        end
        else begin
            bit [7:0] expected_data = reference_memory[trans.address];

            if (trans.read_data !== expected_data) begin
                error_count++;
                `uvm_error("SCOREBOARD",
                    $sformatf("Read mismatch! Port=%s, Addr=%0h, Expected=%0h, Got=%0h",
                    trans.port_sel ? "B" : "A", trans.address, expected_data, trans.read_data))
            end else begin
                read_count++;
                `uvm_info("SCOREBOARD",
                    $sformatf("Read match: Port=%s, Addr=%0h, Data=%0h",
                    trans.port_sel ? "B" : "A", trans.address, trans.read_data), UVM_HIGH)
            end
        end
    endtask

    function void report_phase(uvm_phase phase);
        `uvm_info("SCOREBOARD",
            $sformatf(
                "\n=== SCOREBOARD REPORT ===\n  Write Operations:   %0d\n  Read Operations:    %0d\n  Collisions:         %0d\n  Errors:             %0d\n==========================",
                write_count, read_count, collision_count, error_count), UVM_LOW)
    endfunction
endclass
