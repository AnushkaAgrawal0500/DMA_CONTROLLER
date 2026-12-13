module sync_fifo #(parameter int WIDTH =8, DEPTH =16)(
  input logic clk, rst,wr_en,rd_en,
  input logic[WIDTH-1:0]wr_data,
  output logic [WIDTH-1:0] rd_data,
  output logic full, empty);


 localparam int AW=$clog2(DEPTH); //box number
  logic [AW-1:0]wptr,rptr;
  logic [AW:0]count;
  logic [WIDTH-1:0] mem [0:DEPTH-1];
  
  logic do_wr,do_rd;
  
  always_comb begin
  full= (count==DEPTH);
  empty = (count == 0);
    do_wr = wr_en && !full;
    do_rd = rd_en && !empty;
  end
   always_ff@(posedge clk)begin
    if(rst)begin
      wptr<= 0;
      rptr<=0;
      count<=0;
      rd_data<=0;
    end
    else begin
      if(do_wr) begin
        mem[wptr]<=wr_data;
        wptr<= (wptr==DEPTH-1)? 0: wptr+1;
      end
      if(do_rd)begin
        rd_data<= mem[rptr];
        rptr<= (rptr==DEPTH-1)?0: rptr+1;
      end 
   case ({do_wr,do_rd})
        2'b10: count<= count+1'b1;
        2'b01: count<=count-1'b1;
        default: count<=count;
      endcase
    end
  end
  
  always_ff@(posedge clk)    //assertions
  begin
  if(!rst)begin
  assert (!(wr_en&&full))
  else $warning("WRITE WHEN FULL");
  
  assert (!(rd_en&&empty))
  else $warning("READ WHEN EMPTY");
  
  end
  end
endmodule


  
  
  
   
     