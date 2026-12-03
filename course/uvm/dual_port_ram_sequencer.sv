class dual_port_ram_sequencer extends uvm_sequencer #(dual_port_ram_transaction);
    `uvm_component_utils(dual_port_ram_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
endclass
