module counter_4bit_tb;
  logic clk, rst_n, en;
  logic[3:0]count;
  
  counter_4bit dut(.*);
  
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end
  
  initial begin
    rst_n = 1;
    en = 0;
    
    #2; rst_n = 0;
	#1; if(count!== '0) $error("reset failed"); else $display("reset passed");
    
    #2; rst_n = 1;
    en = 1;
    repeat(3) @(negedge clk);
    #1; if(count === 4'b0011) $display("count passed"); else $error("count failed");
    
    en = 0;
    repeat(2) @(negedge clk);
    #1; if(count !== 4'b0011)$error("enable failed"); else $display("enable passed");
    
    en = 1;
    repeat (13) @(negedge clk);
    #1; if (count !== 4'b0000)$error("rollover failed");else $display("rollover passed");
    $finish;
  end
endmodule
