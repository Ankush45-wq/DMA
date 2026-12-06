class dma_driver extends uvm_driver #(dma_seq_item);
  `uvm_component_utils(dma_driver)
  virtual dma_if vif;
  
  function new(string name = "dma_driver",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    if(!uvm_config_db#(virtual dma_if)::get(
    this,"", "vif",vif))
      `uvm_fatal("Driver", "virtual DMA interface not found")
  endfunction
      
      // driver transcation
   
task run_phase(uvm_phase phase);
  dma_seq_item req;
    wait(vif.rst == 1'b0);

  forever begin

    //Get transaction
    seq_item_port.get_next_item(req);

    `uvm_info("DRV",
      $sformatf("Received ADDR=%h DATA=%h",
                req.reg_addr, req.reg_wdata),
      UVM_MEDIUM)

    //Wait for negedge
    @(vif.drv_cb);

    //Drive signals
    if (req.op == DMA_WRITE) begin
      vif.drv_cb.write_en  <= 1'b1;
      vif.drv_cb.read_en   <= 1'b0;
      vif.drv_cb.reg_addr  <= req.reg_addr;
      vif.drv_cb.reg_wdata <= req.reg_wdata;
    end
    else begin
      vif.drv_cb.write_en  <= 1'b0;
      vif.drv_cb.read_en   <= 1'b1;
      vif.drv_cb.reg_addr  <= req.reg_addr;
    end

    //Check interface after driving
    @(vif.drv_cb);

    `uvm_info("TRACE_INTERFACE",
      $sformatf("ADDR=%h WDATA=%h WRITE_EN=%b",
                vif.reg_addr,
                vif.reg_wdata,
                vif.write_en),
      UVM_LOW)

    //Complete transaction
    vif.drv_cb.write_en <= 1'b0;
    vif.drv_cb.read_en  <= 1'b0;

    seq_item_port.item_done();

	  end
	endtask
endclass
    
    
    
    
    
    
    
    
    
    
    
    
    