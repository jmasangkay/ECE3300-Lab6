`timescale 1ns / 1ps

module button_control_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg btn = 0;

    wire running;

    integer errors = 0;

    button_control #(
        .DEBOUNCE_COUNT(5)
    ) DUT (
        .clk(clk),
        .reset_n(reset_n),
        .btn(btn),
        .running(running)
    );

    always #5 clk = ~clk;

    task press_button;
        begin
            @(negedge clk);
            btn = 1;

            repeat (10) @(negedge clk);

            btn = 0;

            repeat (10) @(negedge clk);
        end
    endtask

    task check_running;
        input expected;
        begin
            #1;

            if (running !== expected) begin
                errors = errors + 1;

                $display("FAIL: Expected %b, Got %b",
                         expected, running);
            end

            else
                $display("PASS: Running = %b", running);
        end
    endtask

    initial begin

        // Test 1: Initial reset
        repeat (2) @(negedge clk);
        reset_n = 1;

        check_running(0);

        // Test 2: Start stopwatch
        press_button;
        check_running(1);

        // Test 3: Pause stopwatch
        press_button;
        check_running(0);

        // Test 4: Continue stopwatch
        press_button;
        check_running(1);

        // Test 5: Pause again
        press_button;
        check_running(0);

        // Test 6: Reject short button pulse
        @(negedge clk);
        btn = 1;

        repeat (2) @(negedge clk);
        btn = 0;

        repeat (10) @(negedge clk);
        check_running(0);

        // Test 7: Hold button
        @(negedge clk);
        btn = 1;

        repeat (30) @(negedge clk);
        check_running(1);

        repeat (30) @(negedge clk);
        check_running(1);

        // Test 8: Release button
        @(negedge clk);
        btn = 0;

        repeat (10) @(negedge clk);
        check_running(1);

        // Test 9: CPU reset
        @(negedge clk);
        reset_n = 0;

        check_running(0);

        $display("-------------------------");
        $display("Total Errors: %0d", errors);
        $display("-------------------------");

        $finish;

    end

endmodule