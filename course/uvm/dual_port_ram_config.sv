class dual_port_ram_config extends uvm_object;
virtual dual_port_ram_if vif;
uvm_active_passive_enum is_active = UVM_ACTIVE;

`uvm_object_utils(dual_port_ram_config)

function new(string name = "dual_port_ram_config");
super.new(name);
endfunction
endclass
