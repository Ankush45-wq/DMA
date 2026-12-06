class dma_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(dma_scoreboard)
  
  // Receive transactions from Monitor
  uvm_analysis_imp #(dma_seq_item, dma_scoreboard) bus_imp;
  
  // Count received WRITE transactions
  int write_count = 0;
  int read_count = 0;
  
  function new(string name, uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
   // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    bus_imp = new("bus_imp", this);
  endfunction
  
  //Receive transaction from Monitor
  function void write(dma_seq_item tr);
    bit[31:0] expected_addr;
    bit[31:0] expected_data;
    
    //we are checking write transaction
    if (tr.op == DMA_WRITE) begin

      // Select expected values
      case (write_count)

        0: begin
          expected_addr = 32'h08;
          expected_data = 32'h10;
        end

        1: begin
          expected_addr = 32'h0C;
          expected_data = 32'h40;
        end

        2: begin
          expected_addr = 32'h10;
          expected_data = 32'hD8;
        end

        3: begin
          expected_addr = 32'h00;
          expected_data = 32'h01;
        end

        default: begin
          `uvm_error("SB", "Unexpected extra WRITE transaction")
          return;
        end
      endcase

      // Compare actual and expected values
      if ((tr.reg_addr == expected_addr) &&
          (tr.reg_wdata == expected_data)) begin

        `uvm_info("SB",
          $sformatf("PASS: ADDR=%h DATA=%h",
                    tr.reg_addr, tr.reg_wdata),
          UVM_MEDIUM)
      end
      else begin

        `uvm_error("SB",
          $sformatf("FAIL: Expected ADDR=%h DATA=%h, Got ADDR=%h DATA=%h",
                    expected_addr, expected_data,
                    tr.reg_addr, tr.reg_wdata))
      end
      write_count++;
    end
     
    // READ TRANSACTION CHECKIng

    else if (tr.op == DMA_READ) begin

      case (read_count)

        0: begin
          expected_addr = 32'h08;
          expected_data = 32'h10;
        end

        1: begin
          expected_addr = 32'h0C;
          expected_data = 32'h40;
        end

        2: begin
          expected_addr = 32'h10;
          expected_data = 32'hD8;
        end

        default: begin
          `uvm_error("SB", "Unexpected extra READ transaction")
          return;
        end

      endcase

      if ((tr.reg_addr == expected_addr) &&
          (tr.reg_rdata == expected_data)) begin

        `uvm_info("SB",
          $sformatf("READ PASS: ADDR=%h DATA=%h",
                    tr.reg_addr, tr.reg_rdata),
          UVM_MEDIUM)

      end
      else begin

        `uvm_error("SB",
          $sformatf("READ FAIL: Expected ADDR=%h DATA=%h, Got ADDR=%h DATA=%h",
                    expected_addr, expected_data,
                    tr.reg_addr, tr.reg_rdata))
      end

      read_count++;
    end

  endfunction
endclass
  
  
  
  
  
  
  
  
  
  