package FIFO_COVERAGE_pkg;
import FIFO_transaction_pkg::*;

class FIFO_COVERAGE;
FIFO_transaction F_cvg_txn;

covergroup COV_FIFO;
wr_en:coverpoint F_cvg_txn.wr_en;
rd_en:coverpoint F_cvg_txn.rd_en;
full:coverpoint F_cvg_txn.full;
almostfull:coverpoint F_cvg_txn.almostfull;
empty:coverpoint F_cvg_txn.empty;
almostempty:coverpoint F_cvg_txn.almostempty;
overflow:coverpoint F_cvg_txn.overflow;
underflow:coverpoint F_cvg_txn.underflow;
wr_ack:coverpoint F_cvg_txn.wr_ack;

full_cross:cross wr_en ,rd_en ,full
{
      illegal_bins illegal_full= (binsof(rd_en) intersect {1})&& (binsof(full) intersect {1});
}
almostfull_cross:cross wr_en , rd_en ,almostfull;
empty_cross:cross wr_en , rd_en ,empty;
almostempty_cross:cross wr_en , rd_en ,almostempty;
overflow_cross:cross wr_en ,rd_en ,overflow
{
      illegal_bins illegal_overflow= (binsof(wr_en) intersect {0})&& (binsof(overflow) intersect {1});
}
underflow_cross:cross wr_en , rd_en ,underflow
{
      illegal_bins illegal_underflow= (binsof(rd_en) intersect {0})&& (binsof(underflow) intersect {1});
}
wr_ack_cross:cross wr_en , rd_en ,wr_ack{
      illegal_bins illegal_wr_ack= (binsof(wr_en) intersect {0})&& (binsof(wr_ack) intersect {1});
}

endgroup

function new();
COV_FIFO =new();
endfunction 

function void sample_data( FIFO_transaction F_txn);
      F_cvg_txn = F_txn;
      COV_FIFO.sample();   
endfunction



endclass
endpackage