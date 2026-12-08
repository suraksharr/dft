
module tb_fault_testing;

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

    // Load a parallel state through the scan chain
    task automatic load_pattern(input logic [3:0] pattern);
        begin
            SE = 1;
            for (int i = 3; i >= 0; i--) begin
                @(negedge clk);
                SI = pattern[i];
                @(posedge clk);
                #1;
            end
        end
    endtask

    // Check the serial response, MSB first
    task automatic check_scanout(
        input logic [3:0] expected,
        input string test_name
    );
        integer errors;
        begin
            errors = 0;
            SI = 0;

            for (int i = 3; i >= 0; i--) begin

                if (SO !== expected[i]) begin
                    $display(
                        "%s: MISMATCH at bit %0d. Expected=%b, Actual=%b",
                        test_name, i, expected[i], SO
                    );
                    errors++;
                end

                @(posedge clk);
                #1;
            end

            if (errors == 0)
                $display("%s: RESPONSE MATCHED", test_name);
            else
                $display("%s: FAULT DETECTED", test_name);
        end
    endtask

    initial begin

        rst_n = 1;
        SE = 0;
        SI = 0;
        en = 0;

        // Initial reset
        #2;
        rst_n = 0;
        #1;

        @(negedge clk);
        rst_n = 1;

        // --------------------------------
        // TEST 1: STUCK-AT-0 ON Q[2]
        // --------------------------------

        $display("\nTEST 1: SA0 fault on Q[2]");

        // Load 0100
        load_pattern(4'b0100);

        $display("Fault-free state = %b", Q);

        // Inject stuck-at-0
        @(negedge clk);
        force dut.Q[2] = 1'b0;

        // Shift out and compare
        check_scanout(4'b0100, "SA0");

        release dut.Q[2];

        // --------------------------------
        // TEST 2: STUCK-AT-1 ON Q[2]
        // --------------------------------

        $display("\nTEST 2: SA1 fault on Q[2]");

        // Reset before the next experiment
        @(negedge clk);
        rst_n = 0;
        #1;

        @(negedge clk);
        rst_n = 1;

        // Load 0000
        load_pattern(4'b0000);

        $display("Fault-free state = %b", Q);

        // Inject stuck-at-1
        @(negedge clk);
        force dut.Q[2] = 1'b1;

        // Shift out and compare
        check_scanout(4'b0000, "SA1");

        release dut.Q[2];

        $display("\nFault testing completed!");

        $finish;

    end

endmodule
