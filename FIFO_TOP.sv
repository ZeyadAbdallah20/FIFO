
module FIFO_TOP();
bit clk ;
initial begin
      clk=0;
    forever #1 clk=~clk;
end
FIFO_IF IF(clk);
FIFO DUT(IF);
FIFO_TB TEST(IF);
FIFO_monitor MONITOR(IF);

endmodule