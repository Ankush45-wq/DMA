  `include "dma_if.sv"
  `include "dma_pkg.sv"

  module tb_top;
    
  import uvm_pkg::*;
  import dma_pkg::*;

  // Clock
  bit clk = 0;

  always #5 clk = ~clk;

  // Interface
  dma_if intf(clk);


  // DUT
  dma_top dut (
    .clk       (clk),
    .rst       (intf.rst),
    .read_en   (intf.read_en),
    .write_en  (intf.write_en),
    .reg_addr  (intf.reg_addr),
    .reg_wdata (intf.reg_wdata),
    .reg_rdata (intf.reg_rdata),
    .irq       (intf.irq)
  );


  // Initial block
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0,tb_top);
    
    // Set virtual interface
    uvm_config_db#(virtual dma_if)::set(null, "*", "vif", intf);
    
    // Start UVM test
    run_test("dma_test");

  end
    
    initial begin
    intf.rst = 1'b1;// Assert reset
      intf.write_en = 0;
      intf.read_en = 0;

    #10;
    intf.rst = 1'b0;  // Deassert reset
      
      // Wait until READ/WRITE transactions complete
    #140;

    // Second reset
    intf.rst = 1'b1;
    #10;
    intf.rst = 1'b0;
end
endmodule