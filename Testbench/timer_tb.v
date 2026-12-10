`timescale 1ns / 1ps

module timer_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg enable = 0;

    wire tick;

    integer errors = 0;
    integer i;

    timer #(
        .COUNT_MAX(5)
    ) DUT (
        .clk(clk),
        .reset_n(reset_n),
        .enable(enable),
        .tick(tick)
    );

    always #5 clk = ~clk;

    task check_tick;
        input expected;
        begin
            @(posedge clk);
            if (tick !== expected) begin
                errors = errors + 1;
                $display("ERROR: Expected %b, Got %b",
                         expected, tick);
            end
        end
    endtask

    initial begin

        // Test 1: Reset
        repeat (2) @(negedge clk);
        reset_n = 1;

        // Test 2: Timer disabled
        repeat (5) check_tick(0);

        // Test 3: Timer enabled
        @(negedge clk);
        enable = 1;

        for (i = 0; i < 3; i = i + 1) begin
            repeat (4) check_tick(0);
            check_tick(1);
        end

        // Test 4: Pause timer
        @(negedge clk);
        enable = 0;

        repeat (5) check_tick(0);

        // Test 5: Resume timer
        @(negedge clk);
        enable = 1;

        repeat (4) check_tick(0);
        check_tick(1);

        $display("-------------------------");
        $display("Total Errors: %0d", errors);
        $display("-------------------------");

        $finish;

    end

endmodule