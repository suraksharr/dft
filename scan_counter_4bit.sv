module scan_dff (
    input  logic clk,
    input  logic rst_n,
    input  logic SI, D, SE,
    output logic SO, Q
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            Q <= 0;
        else if (SE == 1'b0)
            Q <= D;
        else
            Q <= SI;
    end

    assign SO = Q;

endmodule


module scan_counter_4bit (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       SE,
    input  logic       SI,
    input  logic       en,
    output logic [3:0] Q,
    output logic       SO
);

    logic [3:0] next_count;

    // Functional counter logic
    assign next_count = en ? (Q + 1'b1) : Q;

    // Four scan flip-flops
    scan_dff FF0(clk, rst_n, SI,   next_count[0], SE, , Q[0]);
    scan_dff FF1(clk, rst_n, Q[0], next_count[1], SE, , Q[1]);
    scan_dff FF2(clk, rst_n, Q[1], next_count[2], SE, , Q[2]);
    scan_dff FF3(clk, rst_n, Q[2], next_count[3], SE, SO, Q[3]);

endmodule
