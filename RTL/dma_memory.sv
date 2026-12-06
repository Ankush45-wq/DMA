////////////////////////////DMA_memory_interface/////////////////////////

module dma_memory #(
  parameter ADDR_WIDTH = 32,
  parameter DATA_WIDTH = 32,
  parameter MEM_DEPTH  = 1024
)(
  input clk,
  input rst,
  
  //read request from datapath
  input logic memory_read_en,
  input logic [ADDR_WIDTH-1:0] memory_read_addr,
  
  // write request from datapath
  input logic memory_write_en,
  input logic [ADDR_WIDTH-1:0] memory_write_addr,
  input logic [DATA_WIDTH-1:0]memory_write_data,
  //read response from memory
  output logic [DATA_WIDTH-1:0] mem_read_data,
  output logic mem_read_data_valid,
  //write response from memory
  output logic mem_write_done
);
  logic [DATA_WIDTH-1:0]mem[MEM_DEPTH-1:0];
  
  
  always_ff @(posedge clk or posedge rst)
    begin
      if(rst)
        begin
          mem_read_data <= 0;
          mem_read_data_valid <= 0;
          mem_write_done <= 0;
        end
      else
        begin
          // default response signals
            mem_read_data_valid <= 1'b0;
            mem_write_done      <= 1'b0;
          
          //memory read
          if(memory_read_en)
            begin
              mem_read_data <= mem[memory_read_addr >> 2];
              mem_read_data_valid <= 1'b1;
            end
          
          //memory write
          if(memory_write_en)
            begin
              mem[memory_write_addr >> 2] <= memory_write_data;
              mem_write_done <= 1'b1;
            end
        end
    end
endmodule
