class dma_sequence extends uvm_sequence #(dma_seq_item);
  `uvm_object_utils(dma_sequence)
  
  function new(string name = "dma_sequence");
    super.new(name);
  endfunction
  
  
  task body();
    
    //write call
    write_reg(32'h08, 32'h10); //SRC_ADDR
    write_reg(32'h0C, 32'h40); //DST_ADDR
    write_reg(32'h10, 32'hd8); //LENGTH IN BYTES
    write_reg(32'h00, 32'h01);//START
    
    //read call
    read_reg(32'h08);
    read_reg(32'h0C);
    read_reg(32'h10);
    
  endtask
  
  //write task
  task write_reg(input bit [31:0] target_reg_addr,
                 input  bit [31:0] write_data);
    dma_seq_item req;
    
    req = dma_seq_item::type_id::create("req");
    
    start_item(req);
    if(!req.randomize() with{
      op ==  DMA_WRITE;
      reg_addr == local::target_reg_addr;
      reg_wdata == local::write_data;
    }) begin
      `uvm_fatal("DMA_SEQ", "Register write  item randomization failed")
    end
    
      
   `uvm_info("SEQ",
      $sformatf("ADDR=%h DATA=%h",req.reg_addr, req.reg_wdata),UVM_MEDIUM)
    finish_item(req);
  endtask
    
    //read task
    task read_reg(input bit [31:0] target_reg_addr);

  dma_seq_item req;

  req = dma_seq_item::type_id::create("req");

  start_item(req);

  if(!req.randomize() with {
    op == DMA_READ;
    reg_addr == local::target_reg_addr;
  }) begin
    `uvm_fatal("DMA_SEQ", "READ item randomization failed")
  end

  `uvm_info("SEQ",
    $sformatf("READ ADDR=%h", req.reg_addr),
    UVM_MEDIUM)

  finish_item(req);
  endtask
endclass