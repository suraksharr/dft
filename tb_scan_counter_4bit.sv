module tb_scan_counter_4bit;

    logic clk, rst_n, SE, SI, en;
    logic [3:0] Q;
    logic SO;

    scan_counter_4bit dut (
        .clk(clk),
        .rst_n(rst_n),
        .SE(SE),
        .SI(SI),
        .en(en),
        .Q(Q),
        .SO(SO)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        rst_n = 1;
        SE = 0;
        SI = 0;
        en = 0;

        // TEST 1: Asynchronous reset
        #2;
        rst_n = 0;
        #1;

        if (Q !== 4'b0000)
            $error("TEST 1 FAILED: Reset");
        else
            $display("TEST 1 PASSED: Reset");

        @(negedge clk);
        rst_n = 1;

        // TEST 2: Shift-in pattern 0011
SE = 1;

SI = 0;
@(posedge clk); #1;

SI = 0;
@(posedge clk); #1;

SI = 1;
@(posedge clk); #1;

SI = 1;
@(posedge clk); #1;

if (Q !== 4'b0011)
    $error("TEST 2 FAILED: Shift-in");
else
    $display("TEST 2 PASSED: Shift-in, Q = %b", Q);

        // TEST 3: Functional capture
        @(negedge clk);
        SE = 0;
        en = 1;

        @(posedge clk);
        #1;

        if (Q !== 4'b0100)
            $error("TEST 3 FAILED: Capture");
        else
            $display("TEST 3 PASSED: Capture, Q = %b", Q);

        // TEST 4: Shift-out captured response
        @(negedge clk);
        SE = 1;
        en = 0;
        SI = 0;

        // Sample SO before each shift edge
        if (SO !== 1'b0) $error("TEST 4 FAILED: Shift-out bit 1");
        else $display("Shift-out bit 1 = %b", SO);

        @(posedge clk); #1;

        if (SO !== 1'b1) $error("TEST 4 FAILED: Shift-out bit 2");
        else $display("Shift-out bit 2 = %b", SO);

        @(posedge clk); #1;

        if (SO !== 1'b0) $error("TEST 4 FAILED: Shift-out bit 3");
        else $display("Shift-out bit 3 = %b", SO);

        @(posedge clk); #1;

        if (SO !== 1'b0) $error("TEST 4 FAILED: Shift-out bit 4");
        else $display("Shift-out bit 4 = %b", SO);

        // TEST 5: Functional hold
        @(negedge clk);
        SE = 0;
        en = 0;

        @(posedge clk);
        #1;

        if (Q !== 4'b0000)
            $error("TEST 5 FAILED: Functional hold");
        else
            $display("TEST 5 PASSED: Functional hold");

        $display("Stage 5 tests completed!");

        $finish;

    end

endmodule
