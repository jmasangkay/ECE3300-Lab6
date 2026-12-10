`timescale 1ns / 1ps

module top_stopwatch_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg btnC = 0;

    wire [6:0] seg;
    wire [7:0] an;
    wire dp;

    wire [23:0] time_value;

    reg [23:0] saved_time;

    integer errors = 0;

    top_stopwatch #(
        .TIMER_COUNT(5),
        .DEBOUNCE_COUNT(3),
        .REFRESH_COUNT(4)
    ) DUT (
        .clk(clk),
        .reset_n(reset_n),
        .btnC(btnC),
        .seg(seg),
        .an(an),
        .dp(dp)
    );

    assign time_value = {
        DUT.min_tens,
        DUT.min_ones,
        DUT.sec_tens,
        DUT.sec_ones,
        DUT.frac_tens,
        DUT.frac_ones
    };

    always #5 clk = ~clk;

    task press_button;
        begin
            @(negedge clk);
            btnC = 1;

            repeat (10) @(negedge clk);

            btnC = 0;

            repeat (10) @(negedge clk);
        end
    endtask

    task check;
        input condition;
        input [255:0] message;

        begin
            if (condition !== 1'b1) begin
                errors = errors + 1;
                $display("FAIL: %0s", message);
            end
            else
                $display("PASS: %0s", message);
        end
    endtask

    initial begin

        // Test 1: Initial reset
        repeat (2) @(negedge clk);
        reset_n = 1;

        check(time_value == 24'h000000,
              "Initial reset");

        check(DUT.running == 0,
              "Initially stopped");

        // Test 2: Remain stopped
        repeat (30) @(negedge clk);

        check(time_value == 24'h000000,
              "Stopped counter");

        // Test 3: Start stopwatch
        press_button;

        check(DUT.running == 1,
              "Start stopwatch");

        repeat (50) @(negedge clk);

        check(time_value > 0,
              "Stopwatch counting");

        // Test 4: Pause stopwatch
        press_button;

        check(DUT.running == 0,
              "Pause stopwatch");

        saved_time = time_value;

        repeat (50) @(negedge clk);

        check(time_value == saved_time,
              "Time remains unchanged");

        // Test 5: Continue stopwatch
        press_button;

        check(DUT.running == 1,
              "Continue stopwatch");

        repeat (50) @(negedge clk);

        check(time_value > saved_time,
              "Counting resumes");

        // Test 6: Reset while running
        @(negedge clk);
        reset_n = 0;

        #1;

        check(time_value == 24'h000000,
              "Reset clears time");

        check(DUT.running == 0,
              "Reset stops stopwatch");

        // Test 7: Remain stopped after reset
        repeat (2) @(negedge clk);
        reset_n = 1;

        repeat (50) @(negedge clk);

        check(time_value == 24'h000000,
              "Stopped after reset");

        $display("-------------------------");
        $display("Total Errors: %0d", errors);
        $display("-------------------------");

        $finish;

    end

endmodule