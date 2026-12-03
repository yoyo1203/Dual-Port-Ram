class random_sequence extends uvm_sequence #(dual_port_ram_transaction);
    `uvm_object_utils(random_sequence)

    function new(string name = "random_sequence");
        super.new(name);
    endfunction

    task body();
        dual_port_ram_transaction trans;

        // Generate 5000 random transactions
        repeat(5000) begin
            trans = dual_port_ram_transaction::type_id::create("trans");
            start_item(trans);
            // Inject periodic dual-port collision writes so collision bins/crosses are exercised.
            if ($urandom_range(0, 99) < 8) begin
                trans.dual_collision_write = 1;
                trans.address = $urandom_range(0,255);
                trans.data    = $urandom_range(0,255);
                trans.data_b  = $urandom_range(0,255);
                trans.delay   = $urandom_range(0, 5);
            end
            else begin
                if (!trans.randomize() with { dual_collision_write == 0; })
                    `uvm_error("RANDSEQ", "Randomization failed");
                trans.delay = $urandom_range(0, 5);
            end
            finish_item(trans);
        end
    endtask
endclass

class directed_sequence extends uvm_sequence #(dual_port_ram_transaction);
    `uvm_object_utils(directed_sequence)

    function new(string name = "directed_sequence");
        super.new(name);
    endfunction

    task body();
        dual_port_ram_transaction trans;

        // Test 1: Basic write/read
        `uvm_info("SEQ", "Test 1: Basic write/read operations", UVM_LOW)
        repeat(100) begin
            // Write to random address
            trans = create_transaction(1, $urandom_range(0,1), $urandom_range(0,255), $urandom_range(0,255));
            start_item(trans); finish_item(trans);

            // Read from same address
            trans = create_transaction(0, trans.port_sel, trans.address, 0);
            start_item(trans); finish_item(trans);
        end

        // Test 2: Simultaneous access collision
        `uvm_info("SEQ", "Test 2: Collision scenarios", UVM_LOW)
        repeat(50) begin
            bit [7:0] shared_addr = $urandom_range(0,255);

            // Port A write
            trans = create_transaction(1, 0, shared_addr, $urandom_range(0,255));
            start_item(trans); finish_item(trans);

            // Simultaneous Port B access to same address
            trans = create_transaction($urandom_range(0,1), 1, shared_addr, $urandom_range(0,255));
            start_item(trans); finish_item(trans);
        end

        // Test 3: Power modes
        `uvm_info("SEQ", "Test 3: Power mode testing", UVM_LOW)
        // Test sleep mode
        trans = create_transaction(1, 0, 8'h10, 8'hAA);
        start_item(trans); finish_item(trans);

        // Test 4: Edge cases
        `uvm_info("SEQ", "Test 4: Edge cases", UVM_LOW)
        // Address 0 and 255
        trans = create_transaction(1, 0, 0, 8'hFF);
        start_item(trans); finish_item(trans);
        trans = create_transaction(1, 1, 255, 8'hAA);
        start_item(trans); finish_item(trans);

        // Test 5: Data patterns
        `uvm_info("SEQ", "Test 5: Data pattern testing", UVM_LOW)
        test_data_patterns();
    endtask

    function dual_port_ram_transaction create_transaction(
        bit is_write, bit port_sel, bit [7:0] addr, bit [7:0] data);

        dual_port_ram_transaction trans;
        trans = dual_port_ram_transaction::type_id::create("trans");
        trans.is_write = is_write;
        trans.port_sel = port_sel;
        trans.address = addr;
        trans.data = data;
        trans.delay = $urandom_range(0, 2);
        return trans;
    endfunction

    task test_data_patterns();
        dual_port_ram_transaction trans;
        bit [7:0] patterns[8] = '{8'h00, 8'hFF, 8'hAA, 8'h55,
                                  8'h0F, 8'hF0, 8'h33, 8'hCC};

        foreach(patterns[i]) begin
            trans = create_transaction(1, 0, i, patterns[i]);
            start_item(trans); finish_item(trans);
            trans = create_transaction(0, 0, i, 0);
            start_item(trans); finish_item(trans);
        end
    endtask
endclass

// Drives dual_collision_write items so both ports latch the same addr then assert wr_n together.
class collision_write_sequence extends uvm_sequence #(dual_port_ram_transaction);
    `uvm_object_utils(collision_write_sequence)

    function new(string name = "collision_write_sequence");
        super.new(name);
    endfunction

    task body();
        dual_port_ram_transaction trans;
        bit [7:0] addrs[$] = '{8'h10, 8'h55, 8'hFF, 8'h00, 8'h7C};

        foreach (addrs[i]) begin
            trans = dual_port_ram_transaction::type_id::create($sformatf("coll_%0d", i));
            trans.dual_collision_write = 1;
            trans.address = addrs[i];
            trans.data    = 8'hAA ^ addrs[i];
            trans.data_b  = 8'hBB ^ addrs[i];
            trans.delay   = 2;
            start_item(trans);
            finish_item(trans);
        end
    endtask
endclass

