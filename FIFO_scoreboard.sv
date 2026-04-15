package FIFO_scoreboard_pkg;
import FIFO_transaction_pkg::*;
import SHARED_pkg::*;

class FIFO_scoreboard ; 

 logic [FIFO_WIDTH-1:0] data_out_ref=0;
 logic full_ref=0;
 logic empty_ref=1;
 logic almostfull_ref=0;
 logic almostempty_ref=0;
 logic overflow_ref=0;
 logic underflow_ref=0;
 logic wr_ack_ref=0;
 logic[FIFO_WIDTH-1:0] fifo[$];


 function check_data(FIFO_transaction F_txn); 
      referance_model(F_txn);
      if (data_out_ref!==F_txn.data_out) begin
          $display("data_out_ref=%d,F_txn.data_out=%d",data_out_ref,F_txn.data_out);
          error_count++;
      end
      else if (full_ref!==F_txn.full) begin
          $display("full_ref=%d,F_txn.full=%d",full_ref,F_txn.full);
          error_count++;
          
      end
      else if (empty_ref!==F_txn.empty) begin
          $display("empty_ref=%d,F_txn.empty=%d",empty_ref,F_txn.empty);
          error_count++;
      end
      else if (almostfull_ref!==F_txn.almostfull) begin
          $display("almostfull_ref=%d,F_txn.almostfull=%d",almostfull_ref,F_txn.almostfull);
          error_count++;
      end
      else if (almostempty_ref!==F_txn.almostempty) begin
          $display("almostempty_ref=%d,F_txn.almostempty=%d",almostempty_ref,F_txn.almostempty);
          error_count++;
      end
      else if (overflow_ref!==F_txn.overflow) begin
          $display("overflow_ref=%d,F_txn.overflow=%d",overflow_ref,F_txn.overflow);
          error_count++;
      end
      else if (underflow_ref!==F_txn.underflow) begin
          $display("underflow_ref=%d,F_txn.underflow=%d",underflow_ref,F_txn.underflow);
          error_count++;
      end
      else if (wr_ack_ref!==F_txn.wr_ack) begin
          $display("wr_ack_ref=%d,F_txn.wr_ack=%d",wr_ack_ref,F_txn.wr_ack);
          error_count++;
      end
      else begin
          correct_count++;
      end

 endfunction

 function referance_model(FIFO_transaction F_txn); 
     int write_and_read=0;  
     if (!F_txn.rst_n) begin
        data_out_ref=0;
        underflow_ref=0;
        overflow_ref=0;
        wr_ack_ref=0;
        fifo.delete();
        write_and_read=1;

     end
     else if (F_txn.wr_en&&F_txn.rd_en) begin
          write_and_read=1;
          if(fifo.size()==FIFO_DEPTH)begin
          data_out_ref=fifo.pop_front();
          wr_ack_ref=0;
          overflow_ref=1;
          underflow_ref=0;
           end
           else if (fifo.size()==0) begin
          fifo.push_back(F_txn.data_in);
          wr_ack_ref=1;
          overflow_ref=0;
          underflow_ref=1;
               
           end
           else begin
    
           fifo.push_back(F_txn.data_in);         
           data_out_ref = fifo.pop_front();       
          wr_ack_ref = 1;
          overflow_ref = 0;
           underflow_ref = 0;
     end
     end
if (!write_and_read) begin
     
          if (F_txn.wr_en&&fifo.size()!=FIFO_DEPTH) begin
          fifo.push_back(F_txn.data_in);
          wr_ack_ref=1;
          overflow_ref=0;
          end
          else  begin
          wr_ack_ref=0;
               if (F_txn.wr_en&& fifo.size()==FIFO_DEPTH) begin
               overflow_ref=1;
                end
                else begin
                overflow_ref=0;
                end

               
          end
          if (F_txn.rd_en&&fifo.size()!=0) begin
          data_out_ref=fifo.pop_front();
          underflow_ref=0;
          end
          else begin
               if (F_txn.rd_en&&fifo.size()==0) begin
               underflow_ref=1;
               end
               else begin
               underflow_ref=0;
               end
          end

     end


      full_ref=fifo.size()==FIFO_DEPTH;
      empty_ref=fifo.size()==0;
      almostfull_ref=fifo.size()==FIFO_DEPTH-1;
      almostempty_ref=fifo.size()==1;

 endfunction 





endclass

endpackage