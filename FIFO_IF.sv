interface FIFO_IF (clk);
parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;
  localparam max_fifo_addr = $clog2(FIFO_DEPTH);
  input logic clk;
  logic [FIFO_WIDTH-1:0] data_in;
  logic rst_n, wr_en, rd_en;
  logic [FIFO_WIDTH-1:0] data_out;
  logic wr_ack, overflow;
  logic full, empty, almostfull, almostempty, underflow;
  modport DUT (input clk,rst_n,wr_en,rd_en, input data_in,output  data_out,output wr_ack, overflow, full, empty, almostfull, almostempty, underflow );
  modport TEST(input clk, output rst_n,wr_en,rd_en, output  data_in,input  data_out,input wr_ack, overflow, full, empty, almostfull, almostempty, underflow );
  modport MONITOR(input clk, input rst_n,wr_en,rd_en, input data_in,input  data_out,input wr_ack, overflow, full, empty, almostfull, almostempty, underflow);
  

endinterface