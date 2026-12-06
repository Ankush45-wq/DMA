//================================DMA register=====================
module dma_reg #(
  parameter ADDR_WIDTH = 32,
  parameter DATA_WIDTH = 32
)(
  input logic rst,
  input logic clk,
  
  // CPU <--->dma_reg
  input logic read_en,
  input logic write_en,
  input logic [ADDR_WIDTH-1:0] reg_addr,
  input logic [DATA_WIDTH-1:0] reg_wdata,
  output logic [DATA_WIDTH-1:0] reg_rdata,
  
  
  //DMA configuration     dma_reg----> DMA core
  output logic [ADDR_WIDTH-1:0]src_addr,
  output logic [ADDR_WIDTH-1:0]dst_addr,
  output logic [DATA_WIDTH-1:0]length,
  output logic start,

  
  //DMA status     DMA core ---------->dma_reg
  input logic busy,
  input logic done,
  input logic error,
  
  //DMA interrupt
  input logic irq_transfer_done
);
  localparam logic [ADDR_WIDTH-1:0] ADDR_CONTROL    = 32'h0000_0000;
  localparam logic [ADDR_WIDTH-1:0] ADDR_STATUS     = 32'h0000_0004;
  localparam logic [ADDR_WIDTH-1:0] ADDR_SRC_ADDR   = 32'h0000_0008;
  localparam logic [ADDR_WIDTH-1:0] ADDR_DST_ADDR   = 32'h0000_000C;
  localparam logic [ADDR_WIDTH-1:0] ADDR_LENGTH     = 32'h0000_0010;
  localparam logic [ADDR_WIDTH-1:0] ADDR_IRQ_STATUS = 32'h0000_0014;
  localparam logic [ADDR_WIDTH-1:0] ADDR_VERSION    = 32'h0000_0018;
  
  //rgister storage
  logic [ADDR_WIDTH-1:0] src_addr_reg;
  logic [ADDR_WIDTH-1:0] dst_addr_reg;
  logic [DATA_WIDTH-1:0]length_reg;
  
  logic start_reg;
  logic irq_status_reg;
  
  //fixed version;
  localparam logic [DATA_WIDTH-1:0] version_value = 32'h0001_0000;
//write 
always_ff @(posedge clk or posedge rst)
  begin
    if(rst) begin
      src_addr_reg <= 0;
      dst_addr_reg <= 0;
      length_reg <= 0;
      start_reg <= 0;
      irq_status_reg <= 1'b0;
    end
    
    else
      begin
      start_reg <= 0;
      if(write_en)
        begin
          case(reg_addr)
           ADDR_SRC_ADDR:begin
            src_addr_reg <= reg_wdata;
           end
            ADDR_DST_ADDR:begin
              dst_addr_reg <= reg_wdata;
            end
            ADDR_LENGTH:begin
              length_reg <= reg_wdata;
            end
            ADDR_CONTROL:begin
              if(reg_wdata[0] &&
                 !busy && 
                 !start_reg && 
                 length_reg != 0 && 
                 length_reg[1:0]==2'b00
                )
                begin
                  start_reg <= 1'b1;
                end
            end
            default:
              begin
              end
          endcase
           //CPU clear
          if(reg_addr == ADDR_IRQ_STATUS && reg_wdata[0])
              begin
              	irq_status_reg <= 0;
              end
        end
    if(irq_transfer_done)
              begin
                 irq_status_reg <= 1'b1;
              end
      end
  end
assign src_addr = src_addr_reg;
assign dst_addr = dst_addr_reg;
assign length = length_reg;
assign start = start_reg;
  
  //read
  always_comb begin
    reg_rdata = 0;
    if(read_en)
      begin
        case(reg_addr)
          ADDR_SRC_ADDR:
            reg_rdata = src_addr_reg;
          ADDR_DST_ADDR:
            reg_rdata = dst_addr_reg;
          ADDR_LENGTH:
            reg_rdata = length_reg;
          ADDR_CONTROL:
            reg_rdata[0] = start_reg;
          ADDR_STATUS: begin
              reg_rdata[0] = busy;
              reg_rdata[1] = done;
              reg_rdata[2] = error;
          end
          ADDR_IRQ_STATUS:
            begin
              reg_rdata[0] = irq_status_reg;
            end
          ADDR_VERSION:
            reg_rdata = version_value;
          default:
            begin
              //
            end
        endcase
      end
  	end
endmodule
