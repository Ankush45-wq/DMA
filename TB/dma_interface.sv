interface dma_if(input logic clk);
  logic rst;
  
  //CPU-->DMA
  logic read_en;
  logic write_en;
  logic [31:0]reg_addr;
  logic [31:0]reg_wdata;
  
  //DMA --> CPU
  logic [31:0]reg_rdata;
  logic irq;
  
  // Driver places requests before the DUT's next rising edge.
  clocking drv_cb @(negedge clk);
    default output #0;
    output read_en; 
    output write_en; 
    output reg_addr;
    output reg_wdata;
  endclocking

  // Monitor samples the request seen by the DUT at the rising edge.
  clocking mon_cb @(posedge clk);
    default input #1step;
    input read_en; 
    input write_en;
    input reg_addr;
    input reg_wdata;
    input reg_rdata;
    input irq;
  endclocking

endinterface