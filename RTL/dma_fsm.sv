////////////////////////////////dma_fsm/////////////////////////////////
module dma_fsm(
  input clk,
  input rst,
  
  //start from logic register
  input logic start,
  
  //feedback from dma_datapath
  input logic remaining_zero,
  input logic last_word,
  input logic read_data_valid,
  input logic write_done,
  
  //Signals from fsm to datapath
  
  output logic read_en,
  output logic write_en,
  output logic capture_read_data,
  output logic update_addr,
  output logic update_count,
  
  //status
  output logic busy,
  output logic done,
  output logic irq_transfer_done
  
);
 //state declartion
  typedef enum logic [2:0] {
    IDLE,
    READ,
    WAIT_READ,
    WRITE,
    WAIT_WRITE,
    UPDATE,
    DONE
  } state_reg;
  state_reg state, next_state;
  //state register
  always_ff@(posedge clk or posedge rst)
    begin
      if(rst)
        begin
          state <= IDLE;
        end
      else
        begin
          state <= next_state;
        end
    end
  
  //next_state  logic
  always_comb
    begin
      next_state = state;
      case(state)
        IDLE:
          begin
            if(start)
              begin
                next_state = READ;
              end
          end
        READ:
          begin
            next_state =  WAIT_READ;
          end
        WAIT_READ:
         begin
           if(read_data_valid)
             begin
                next_state = WRITE;
             end
           else
             begin
               next_state =  WAIT_READ;
             end
         end
        WRITE:
              begin
                  next_state = WAIT_WRITE;
              end
        WAIT_WRITE:
          begin
            if(write_done)
              next_state = UPDATE;
          end
        UPDATE:
          begin
            if(last_word)
              begin
                next_state =  DONE;
              end
            else
              begin
                next_state = READ;
              end
          end
        DONE:
          begin
            next_state = IDLE;
          end
        default:
          begin
          	next_state = IDLE;
          end
      endcase
    end
  
  
  //output logic
  always_comb
    begin
      read_en = 1'b0;
      write_en = 1'b0;
      capture_read_data = 1'b0;
      update_addr = 1'b0;
      update_count =  1'b0;
      
      busy              = 1'b0;
      done              = 1'b0;
      irq_transfer_done = 1'b0;

      
      case(state)
        IDLE:
          begin
            busy = 1'b0;
          end
        READ:
          begin
            busy = 1'b1;
            read_en =  1'b1;
          end
        WAIT_READ:
          begin
            busy = 1'b1;
            if(read_data_valid)
              begin
                capture_read_data  =  1'b1;
              end  
          end
        WRITE:
          begin
            busy = 1'b1;
            write_en =1'b1;
          end
        WAIT_WRITE:
          begin
            busy = 1'b1;
            write_en = 0;
          end
        UPDATE:
          begin
            busy = 1'b1;
            update_addr = 1'b1;
            update_count =  1'b1;
          end
        DONE:
          begin
            busy = 1'b0;
            done = 1'b1;
            irq_transfer_done = 1'b1;
          end
        default:
          busy = 1'b0;
      endcase
    end
endmodule

///////////////////////