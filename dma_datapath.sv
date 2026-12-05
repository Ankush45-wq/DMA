////////////////////////////dma_datapath/////////////////////////////////////
module dma_datapath #(
  parameter ADDR_WIDTH = 32,
  parameter DATA_WIDTH = 32
)(
  input rst,
  input clk,
  
  // configuration from dma_reg
  input logic [ADDR_WIDTH-1:0]src_addr,
  input logic [ADDR_WIDTH-1:0]dst_addr,
  input logic [DATA_WIDTH-1:0]length,
  
  //start from DMA reg
  input logic start,  
  
  // configuration from FSM
  input logic read_en,
  input logic write_en,
  input logic capture_read_data,
  input logic update_addr,
  input logic update_count,
  
  //////////interface with DMA memory
  
  //datapath -> memory
  output logic memory_read_en,
  output logic [ADDR_WIDTH-1:0] memory_read_addr,
  
  output logic memory_write_en,
  output logic [ADDR_WIDTH-1:0] memory_write_addr,
  output logic [DATA_WIDTH-1:0]memory_write_data,
  
  //memory -> datapath
  input logic [DATA_WIDTH-1:0] mem_read_data,
  input logic mem_read_data_valid,
  input logic mem_write_done,
  
  
  //feedback from fsm
  output logic remaining_zero,
  output logic last_word,
  output logic read_data_valid,
  output logic write_done
);
  logic [ADDR_WIDTH-1:0] src_addr_current;
  logic [ADDR_WIDTH-1:0] dst_addr_current;
  logic [DATA_WIDTH-1:0] remaining_count;
  logic [DATA_WIDTH-1:0] read_data_reg;

  //========DATAPATH REGISTER============
  always_ff @(posedge clk or posedge rst)
    begin
      if(rst)
        begin
          src_addr_current <= 32'b0;
          dst_addr_current <= 32'b0;
          remaining_count  <= 32'b0;
          read_data_reg    <= 32'b0;
        end
      else
        begin
          //start new dma transfer
          if(start) begin

            src_addr_current <= src_addr;
            dst_addr_current <= dst_addr;
            remaining_count  <= length >> 2;

        end
        else begin

            if(capture_read_data) begin
                read_data_reg <= mem_read_data;
            end

            if(update_addr) begin
                src_addr_current <= src_addr_current + 32'h4;
                dst_addr_current <= dst_addr_current + 32'h4;
            end

            if(update_count) begin
                remaining_count <= remaining_count - 1'b1;
            end
        end
     end
   end
  //==============MEMORY read interface============
  assign memory_read_en =  read_en;
  assign memory_read_addr = src_addr_current;
      
  //==============MEMORY write interface===========
  assign memory_write_en = write_en;
  assign memory_write_addr = dst_addr_current;
  assign memory_write_data = read_data_reg;
  
  //=============feedback signals to FSM============
  assign read_data_valid = mem_read_data_valid;
  assign write_done = mem_write_done;
  assign last_word = (remaining_count == 1);
  assign remaining_zero = (remaining_count == 0);
endmodule
  
//////////////