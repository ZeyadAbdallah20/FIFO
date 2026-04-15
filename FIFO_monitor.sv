import FIFO_scoreboard_pkg::*;
import FIFO_transaction_pkg::*;
import FIFO_COVERAGE_pkg::*;
import SHARED_pkg::*;
module FIFO_monitor(FIFO_IF.MONITOR mon);

FIFO_transaction F_txn=new();
FIFO_scoreboard F_sb=new();
FIFO_COVERAGE F_cvg=new();
initial begin
forever begin
wait(drive_input.triggered);
 @(negedge mon.clk);
 F_txn.clk=mon.clk;
 F_txn.rst_n=mon.rst_n;
 F_txn.wr_en=mon.wr_en;
 F_txn.rd_en=mon.rd_en;
 F_txn.data_in=mon.data_in;
 F_txn.data_out=mon.data_out;
 F_txn.full=mon.full;
 F_txn.empty=mon.empty;
 F_txn.almostfull=mon.almostfull;
 F_txn.almostempty=mon.almostempty;
 F_txn.overflow=mon.overflow;
 F_txn.underflow=mon.underflow;
 F_txn.wr_ack=mon.wr_ack;

 fork
      begin 
            F_cvg.sample_data(F_txn);
      end
      begin
            F_sb.check_data(F_txn);
      end
 join
 if (test_finished) begin
      $display("correct_count=%0d",correct_count);
      $display("error_count=%0d",error_count);
      $stop;
 end
 


      
end

end
     
 endmodule