module scan_dff (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       SI, D, SE,
  	output logic 	   SO, Q
  	
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            Q <= 0;
      	else 
          if(SE == 1'b0)
            Q <= D;
      	  else
            Q <= SI;  		
    end
  	assign SO = Q;

endmodule
