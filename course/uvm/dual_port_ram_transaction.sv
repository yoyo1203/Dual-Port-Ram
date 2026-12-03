class dual_port_ram_transaction extends uvm_sequence_item;
    rand bit [7:0] address;
    rand bit [7:0] data;
    rand bit [7:0] data_b; // Port B write data when dual_collision_write==1
    rand bit       is_write;
    rand bit       port_sel; // 0=Port A, 1=Port B (ignored when dual_collision_write)
    rand int       delay;

    bit            collision_detected;
    bit [7:0]      read_data;

    // When 1, driver overlaps address latch + write strobes on both ports (forces RTL write_collision).
    // Not rand: only collision sequences set this; random_sequence leaves default 0.
    bit            dual_collision_write;

    constraint delay_c { delay inside {[0:5]}; }
    constraint addr_c  { address inside {[0:255]}; }

    `uvm_object_utils_begin(dual_port_ram_transaction)
        `uvm_field_int(address, UVM_ALL_ON)
        `uvm_field_int(data, UVM_ALL_ON)
        `uvm_field_int(data_b, UVM_ALL_ON)
        `uvm_field_int(is_write, UVM_ALL_ON)
        `uvm_field_int(port_sel, UVM_ALL_ON)
        `uvm_field_int(delay, UVM_ALL_ON)
        `uvm_field_int(collision_detected, UVM_ALL_ON)
        `uvm_field_int(read_data, UVM_ALL_ON)
        `uvm_field_int(dual_collision_write, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "dual_port_ram_transaction");
        super.new(name);
    endfunction

    function string convert2string();
        if (dual_collision_write)
            return $sformatf("DUAL_COLLISION WRITE Addr=%0h DataA=%0h DataB=%0h Delay=%0d",
                             address, data, data_b, delay);
        return $sformatf("Port: %s, %s, Addr: %0h, Data: %0h, Delay: %0d",
                        port_sel ? "B" : "A",
                        is_write ? "WRITE" : "READ",
                        address, data, delay);
    endfunction
endclass

