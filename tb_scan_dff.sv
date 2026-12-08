module tb_scan_dff;

    logic clk, rst_n;
    logic SI, D, SE;
    logic SO, Q;

    scan_dff dut (.*);

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        rst_n = 1;
        D = 0;
        SI = 0;
        SE = 0;

        #2;
        rst_n = 0;
        #1;

        if (Q !== 1'b0)
            $error("Reset failed");
        else
            $display("Reset passed");

        @(negedge clk);
        rst_n = 1;

        SE = 0;
        D = 1;

        @(posedge clk);
        #1;

        if (Q !== 1'b1)
            $error("Functional mode failed");
        else
            $display("Functional mode passed");

        @(negedge clk);
        SE = 1;
        SI = 0;

        @(posedge clk);
        #1;

        if (Q !== 1'b0)
            $error("Scan mode failed");
        else
            $display("Scan mode passed");

        @(negedge clk);
        SI = 1;

        @(posedge clk);
        #1;

        if (Q !== 1'b1)
            $error("Scan input test failed");
        else
            $display("Scan input test passed");

        if (SO !== Q)
            $error("Scan output failed");
        else
            $display("Scan output passed");

        $display("All scan DFF tests completed");

        $finish;

    end

endmodule
