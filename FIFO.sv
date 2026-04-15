////////////////////////////////////////////////////////////////////////////////
// Author: Kareem Waseem
// Course: Digital Verification using SV & UVM
//
// Description: FIFO Design 
// 
////////////////////////////////////////////////////////////////////////////////
module FIFO(FIFO_IF.DUT fifo_if);
parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;

logic [fifo_if.FIFO_WIDTH-1:0] mem [fifo_if.FIFO_DEPTH-1:0];

logic [fifo_if.max_fifo_addr-1:0] wr_ptr, rd_ptr;
logic [fifo_if.max_fifo_addr:0] count;

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	if (!fifo_if.rst_n) begin
		wr_ptr <= 0;
		fifo_if.wr_ack <= 0;
		fifo_if.overflow <= 0;

	end
	else if (fifo_if.wr_en && count < fifo_if.FIFO_DEPTH) begin
		mem[wr_ptr] <= fifo_if.data_in;
		fifo_if.wr_ack <= 1;
		wr_ptr <= wr_ptr + 1;
		fifo_if.overflow <= 0;
		
	end
	else begin 
		       fifo_if.wr_ack <= 0; 
		if (fifo_if.full & fifo_if.wr_en)
			fifo_if.overflow <= 1;
		else
			fifo_if.overflow <= 0;
	end
end

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	if (!fifo_if.rst_n) begin
		rd_ptr <= 0;
		fifo_if.data_out <= 0;
		fifo_if.underflow <= 0;
		
	end
	else if (fifo_if.rd_en && count != 0) begin
		fifo_if.data_out <= mem[rd_ptr];
		rd_ptr <= rd_ptr + 1;
		fifo_if.underflow <= 0;
	end
	else begin 
		if (fifo_if.empty & fifo_if.rd_en)
			fifo_if.underflow <= 1;
		else
			fifo_if.underflow <= 0;
	end
end

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	if (!fifo_if.rst_n) begin
		count <= 0;
	end
	else begin
		if	( ({fifo_if.wr_en, fifo_if.rd_en} == 2'b10) && !fifo_if.full) 
			count <= count + 1;
		else if ( ({fifo_if.wr_en, fifo_if.rd_en} == 2'b01) && !fifo_if.empty)
			count <= count - 1;
		else if ({fifo_if.wr_en, fifo_if.rd_en} == 2'b11) begin
			if (fifo_if.full) begin
				count <= count - 1;
			end
			else if(fifo_if.empty) begin
				count <= count + 1;
			end
			else begin
				count <= count;
			end
			
		end
	end
end

assign fifo_if.full = (count == fifo_if.FIFO_DEPTH)? 1 : 0;
assign fifo_if.empty = (count == 0)? 1 : 0; 
assign fifo_if.almostfull = (count == fifo_if.FIFO_DEPTH-1)? 1 : 0; 
assign fifo_if.almostempty = (count == 1)? 1 : 0;

//======================assertions==============================
`ifdef SIM
//==========reset behavior==========
property Reset_Behavior ;
	 @(posedge fifo_if.clk) !fifo_if.rst_n |-> (wr_ptr == 0 && rd_ptr == 0 && count == 0);
endproperty
assert property (Reset_Behavior);
cover property (Reset_Behavior);

//==========write acknowledge==========
property Write_Acknowledge;
  @(posedge fifo_if.clk) disable iff (!fifo_if.rst_n)(fifo_if.wr_en && !fifo_if.full) |=> (fifo_if.wr_ack);
endproperty
assert property (Write_Acknowledge);
cover property (Write_Acknowledge);

//==========overflow==========
property Overflow;
  @(posedge fifo_if.clk) disable iff (!fifo_if.rst_n)(fifo_if.wr_en && fifo_if.full) |=>(fifo_if.overflow);
endproperty
assert property (Overflow);
cover property (Overflow);

//==========underflow==========
property Underflow;
  @(posedge fifo_if.clk) disable iff (!fifo_if.rst_n)(fifo_if.rd_en && fifo_if.empty) |=> (fifo_if.underflow);
endproperty
assert property (Underflow);
cover property (Underflow);

//============ Flags==============
always_comb begin
  assert (fifo_if.empty === (count == 0))
    else $error("Empty flag mismatch: count=%0d, empty=%0b", count, fifo_if.empty);

  assert (fifo_if.full === (count == FIFO_DEPTH))
    else $error("Full flag mismatch: count=%0d, full=%0b", count, fifo_if.full);

  assert (fifo_if.almostfull === (count == FIFO_DEPTH-1))
    else $error("Almostfull mismatch: count=%0d, almostfull=%0b", count, fifo_if.almostfull);

  assert (fifo_if.almostempty === (count == 1))
    else $error("Almostempty mismatch: count=%0d, almostempty=%0b", count, fifo_if.almostempty);
end

//===========Pointer Wraparound =============
property wr_ptr_wraparound;
  @(posedge fifo_if.clk) disable iff (!fifo_if.rst_n)
    (wr_ptr == FIFO_DEPTH-1 && fifo_if.wr_en && !fifo_if.full) |=> (wr_ptr == 0);
endproperty
assert property (wr_ptr_wraparound);
cover property (wr_ptr_wraparound);

property rd_ptr_wraparound;
  @(posedge fifo_if.clk) disable iff (!fifo_if.rst_n)
    (rd_ptr == FIFO_DEPTH-1 && fifo_if.rd_en && !fifo_if.empty) |=> (rd_ptr == 0);
endproperty
assert property (rd_ptr_wraparound);
cover property (rd_ptr_wraparound);

property wr_ptr_limit;
  @(posedge fifo_if.clk) disable iff (!fifo_if.rst_n)
    wr_ptr < FIFO_DEPTH;
endproperty
 assert property(wr_ptr_limit);
 cover property(wr_ptr_limit);

property rd_ptr_limit;
  @(posedge fifo_if.clk) disable iff (!fifo_if.rst_n)
    rd_ptr < FIFO_DEPTH;
endproperty
 assert property(rd_ptr_limit);
 cover property(rd_ptr_limit);
 
`endif




endmodule