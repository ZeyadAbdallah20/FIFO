import FIFO_transaction_pkg::*;

import SHARED_pkg::*;
module FIFO_TB(FIFO_IF.TEST test_if);

FIFO_transaction F_txn;

initial begin
  // =======RESET_FIFO========
  F_txn=new();
  test_finished=0;
  test_if.rst_n=0;
  @(negedge test_if.clk);
  ->drive_input;
  test_if.rst_n=1;
  @(negedge test_if.clk);
  ->drive_input;
  // =======RANDOMIZE_FIFO_INPUTS========
  repeat(100000)begin
      assert(F_txn.randomize());
     test_if.rst_n=F_txn.rst_n;
     test_if.wr_en=F_txn.wr_en;
     test_if.rd_en=F_txn.rd_en;
     test_if.data_in=F_txn.data_in;
     @(negedge test_if.clk);
     ->drive_input;
  end
  // =======RESET_FIFO========
    test_if.rst_n=0;
  @(negedge test_if.clk);
  test_if.rst_n=1;
  test_finished=1;
  ->drive_input;
 
  

end


endmodule
