//==============================TOP module=======================
module dma_top #(
  parameter ADDR_WIDTH = 32,
  parameter DATA_WIDTH = 32,
  parameter MEM_DEPTH  = 32
)(
  input rst,
  input clk,
 
  input logic read_en,
  input logic write_en,
  
  input logic [ADDR_WIDTH-1:0]reg_addr,
  input logic [DATA_WIDTH-1:0]reg_wdata,
  
  output logic [DATA_WIDTH-1:0]reg_rdata,
  
   //DMA interrupt 
  output logic irq
);
  
  //DMA reg  <---> DMA core
  logic [ADDR_WIDTH-1:0]src_addr;
  logic [ADDR_WIDTH-1:0]dst_addr;
  logic [DATA_WIDTH-1:0]length;
  logic start;
  
  //DMA core ---> DMA reg
  logic busy;
  logic done;
  logic error;
  logic irq_transfer_done;
  
  //FSM --->datapath
  logic read_en_dp;
  logic write_en_dp;
  logic capture_read_data;
  logic update_addr;
  logic update_count;
  
  //datapath ---> FSM
  logic remaining_zero;
  logic last_word;
  logic read_data_valid;
  logic write_done;
  
  //datapath <--->memory
  logic memory_read_en;
  logic [ADDR_WIDTH-1:0] memory_read_addr;
  
  logic memory_write_en;
  logic [ADDR_WIDTH-1:0] memory_write_addr;
  logic [DATA_WIDTH-1:0]memory_write_data;
  
  //memory <---> datapath
  logic [DATA_WIDTH-1:0] mem_read_data;
  logic mem_read_data_valid;
  logic mem_write_done;
  

  
  //1. DMA REGISTER
  dma_reg #(.ADDR_WIDTH(ADDR_WIDTH),
            .DATA_WIDTH(DATA_WIDTH)
           ) u_dma_reg ( 
    .clk(clk),
    .rst(rst),
    .read_en(read_en),
    .write_en(write_en),
    .reg_addr(reg_addr),
    .reg_wdata(reg_wdata),
    .reg_rdata(reg_rdata),
  
  
  //DMA configuration     dma_reg----> DMA core
    .src_addr(src_addr),
    .dst_addr(dst_addr),
    .length(length),
    .start(start),

  
  //DMA status     DMA core ---------->dma_reg
    .busy(busy),
    .done(done),
    .error(error),
  
  //DMA interrupt
    .irq_transfer_done(irq_transfer_done)
  );
  
  //2.DMA FSM
    dma_fsm u_dma_fsm (

    .clk(clk),
    .rst(rst),

    // Start
    .start(start),

    // Feedback from datapath
    .remaining_zero(remaining_zero),
    .last_word(last_word),
    .read_data_valid(read_data_valid),
    .write_done(write_done),

    // Control to datapath
    .read_en(read_en_dp),
    .write_en(write_en_dp),
    .capture_read_data(capture_read_data),
    .update_addr(update_addr),
    .update_count(update_count),

    // Status
    .busy(busy),
    .done(done),
    .irq_transfer_done(irq_transfer_done)
  );
 
  //3.DMA datapath
   dma_datapath #(
    .ADDR_WIDTH(ADDR_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
  ) u_dma_datapath (

    .rst(rst),
    .clk(clk),

    // Configuration
    .src_addr(src_addr),
    .dst_addr(dst_addr),
    .length(length),
    .start(start),

    // Control from FSM
    .read_en(read_en_dp),
    .write_en(write_en_dp),
    .capture_read_data(capture_read_data),
    .update_addr(update_addr),
    .update_count(update_count),

    // Memory interface
    .memory_read_en(memory_read_en),
    .memory_read_addr(memory_read_addr),

    .memory_write_en(memory_write_en),
    .memory_write_addr(memory_write_addr),
    .memory_write_data(memory_write_data),

     // Memory response
    .mem_read_data(mem_read_data),
    .mem_read_data_valid(mem_read_data_valid),
    .mem_write_done(mem_write_done),

    // Feedback to FSM
    .remaining_zero(remaining_zero),
     .last_word(last_word),
    .read_data_valid(read_data_valid),
    .write_done(write_done)
  );

   //4.DMA memory
  dma_memory #(
    .ADDR_WIDTH(ADDR_WIDTH),
    .DATA_WIDTH(DATA_WIDTH),
    .MEM_DEPTH(MEM_DEPTH)
  ) u_dma_memory (

    .clk(clk),
    .rst(rst),

    // Read request
    .memory_read_en(memory_read_en),
    .memory_read_addr(memory_read_addr),

    // Write request
    .memory_write_en(memory_write_en),
    .memory_write_addr(memory_write_addr),
    .memory_write_data(memory_write_data),

    // Read response
    .mem_read_data(mem_read_data),
    .mem_read_data_valid(mem_read_data_valid),

    // Write response
    .mem_write_done(mem_write_done)
  );


  //================================================
  // INTERRUPT
  //================================================
  assign error = 1'b0;
  assign irq = irq_transfer_done;
endmodule