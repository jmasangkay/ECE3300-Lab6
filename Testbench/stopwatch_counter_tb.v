`timescale 1ns / 1ps

module stopwatch_counter_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg tick = 0;

    wire [3:0] min_tens;
    wire [3:0] min_ones;
    wire [3:0] sec_tens;
    wire [3:0] sec_ones;
    wire [3:0] frac_tens;
    wire [3:0] frac_ones;

    wire [23:0] time_value;

    integer errors = 0;

    assign time_value = {
        min_tens, min_ones,
        sec_tens, sec_ones,
        frac_tens, frac_ones
    };

    stopwatch_counter DUT (
        .clk(clk),
        .reset_n(reset_n),
        .tick(tick),
        .min_tens(min_tens),
        .min_ones(min_ones),
        .sec_tens(sec_tens),
        .sec_ones(sec_ones),
        .frac_tens(frac_tens),
        .frac_ones(frac_ones)
    );

    always #5 clk = ~clk;

    task advance;
        input integer cycles;
        begin
            @(negedge clk);
            tick = 1;

            repeat (cycles) @(posedge clk);

            @(negedge clk);
            tick = 0;
        end
    endtask

    task check_time;
        input [23:0] expected;
        begin
            #1;

            if (time_value !== expected) begin
                errors = errors + 1;
                $display("FAIL: Expected %h, Got %h",
                         expected, time_value);
            end
            else
                $display("PASS: Time = %h", time_value);
        end
    endtask

    initial begin

        // Test 1: Reset
        repeat (2) @(negedge clk);
        reset_n = 1;
        check_time(24'h000000);

        // Test 2: First count
        advance(1);
        check_time(24'h000001);

        // Test 3: Hundredths counting
        advance(98);
        check_time(24'h000099);

        // Test 4: Seconds rollover
        advance(1);
        check_time(24'h000100);

        // Test 5: Pause counting
        repeat (10) @(negedge clk);
        check_time(24'h000100);

        // Test 6: Before one minute
        advance(5899);
        check_time(24'h005999);

        // Test 7: Minute rollover
        advance(1);
        check_time(24'h010000);

        // Test 8: Maximum time
        advance(353999);
        check_time(24'h595999);

        // Test 9: Full stopwatch rollover
        advance(1);
        check_time(24'h000000);

        // Test 10: Reset while counting
        advance(123);
        reset_n = 0;
        check_time(24'h000000);

        $display("-------------------------");
        $display("Total Errors: %0d", errors);
        $display("-------------------------");

        $finish;

    end

endmodule