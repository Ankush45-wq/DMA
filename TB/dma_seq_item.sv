typedef enum bit {
  DMA_READ,
  DMA_WRITE
} dma_op_e;

class dma_seq_item extends uvm_sequence_item;
  rand  dma_op_e op;
  rand bit [31:0]reg_addr;
  rand bit [31:0]reg_wdata;
  logic [31:0] reg_rdata;
  
  `uvm_object_utils_begin(dma_seq_item)
  `uvm_field_enum(dma_op_e, op, UVM_ALL_ON)
  `uvm_field_int(reg_addr, UVM_ALL_ON)
  `uvm_field_int(reg_wdata, UVM_ALL_ON)
  `uvm_field_int(reg_rdata, UVM_ALL_ON)
  `uvm_object_utils_end
  
  function new(string name = "dma_seq_item");
    super.new(name);
  endfunction
endclass