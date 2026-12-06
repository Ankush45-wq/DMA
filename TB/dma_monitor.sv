class dma_monitor extends uvm_monitor;

  `uvm_component_utils(dma_monitor)

  virtual dma_if vif;
  
  //Analysis port
  uvm_analysis_port #(dma_seq_item) ap;

  //constructor
  function new(string name = "dma_monitor",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual dma_if)::get(
          this, "", "vif", vif))
      `uvm_fatal("DMA_MONITOR", "DMA_Virtual interface not found")
      
      //Create analysis port
      ap = new("ap", this);
  endfunction

  // Observe DUT signals
  task run_phase(uvm_phase phase);
    dma_seq_item tr;
 //tr = dma_seq_item::type_id::create("tr");
    forever begin
      @(vif.mon_cb);
      
      // Check for WRITE operation
      if(vif.mon_cb.write_en) begin
        tr = dma_seq_item::type_id::create("tr");
        tr.op = DMA_WRITE;
        tr.reg_addr =  vif.mon_cb.reg_addr;
        tr.reg_wdata = vif.mon_cb.reg_wdata;
        $display("DMA WRITE: ADDR=%h DATA=%h",
                 tr.reg_addr,
                 tr.reg_wdata);
        ap.write(tr);
      end
      
      else if(vif.mon_cb.read_en) begin
        tr = dma_seq_item::type_id::create("tr");
        
        tr.op = DMA_READ;
        tr.reg_addr = vif.mon_cb.reg_addr;
        tr.reg_rdata = vif.mon_cb.reg_rdata;
        $display("DMA READ: ADDR=%h DATA=%h",
                 tr.reg_addr,
                 tr.reg_rdata);
        ap.write(tr);
      end
      
      if (vif.mon_cb.irq) begin
        $display("DMA INTERRUPT RECEIVED");
      
    `uvm_info("MON",
      $sformatf("Observed ADDR=%h DATA=%h",
                tr.reg_addr, tr.reg_wdata),
      UVM_MEDIUM)
      end
    end
  endtask
endclass
        
        
        
        
        
        
        
        
        
        
        
        
        
        
        
        
        
        