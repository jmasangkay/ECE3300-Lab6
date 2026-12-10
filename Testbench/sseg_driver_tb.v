`timescale 1ns / 1ps

module sseg_driver_tb;

    reg clk = 0;
    reg reset_n = 0;

    reg [3:0] min_tens = 1;
    reg [3:0] min_ones = 2;
    reg [3:0] sec_tens = 3;
    reg [3:0] sec_ones = 4;
    reg [3:0] frac_tens = 5;
    reg [3:0] frac_ones = 6;

    wire [6:0] seg;
    wire [7:0] an;
    wire dp;

    integer errors = 0;

    sseg_driver #(
        .REFRESH_COUNT(4)
    ) DUT (
        .clk(clk),
        .reset_n(reset_n),
        .min_tens(min_tens),
        .min_ones(min_ones),
        .sec_tens(sec_tens),
        .sec_ones(sec_ones),
        .frac_tens(frac_tens),
        .frac_ones(frac_ones),
        .seg(seg),
        .an(an),
        .dp(dp)
    );

    always #5 clk = ~clk;

    task check_display;

        input [7:0] expected_an;
        input [6:0] expected_seg;
        input expected_dp;

        begin

            #1;

            if (an !== expected_an ||
                seg !== expected_seg ||
                dp !== expected_dp) begin

                errors = errors + 1;

                $display("FAIL: AN=%b SEG=%b DP=%b",
                         an, seg, dp);

            end

            else
                $display("PASS: AN=%b SEG=%b DP=%b",
                         an, seg, dp);

        end

    endtask

    initial begin

        // Reset display driver
        repeat (2) @(negedge clk);
        reset_n = 1;

        // Test 1: Fraction ones = 6
        check_display(8'b11111110, 7'b0000010, 1);

        // Test 2: Fraction tens = 5
        repeat (4) @(negedge clk);
        check_display(8'b11111101, 7'b0010010, 1);

        // Test 3: Seconds ones = 4
        repeat (4) @(negedge clk);
        check_display(8'b11111011, 7'b0011001, 0);

        // Test 4: Seconds tens = 3
        repeat (4) @(negedge clk);
        check_display(8'b11110111, 7'b0110000, 1);

        // Test 5: Minutes ones = 2
        repeat (4) @(negedge clk);
        check_display(8'b11101111, 7'b0100100, 0);

        // Test 6: Minutes tens = 1
        repeat (4) @(negedge clk);
        check_display(8'b11011111, 7'b1111001, 1);

        // Test 7: Display scanning rollover
        repeat (4) @(negedge clk);
        check_display(8'b11111110, 7'b0000010, 1);

        $display("-------------------------");
        $display("Total Errors: %0d", errors);
        $display("-------------------------");

        $finish;

    end

endmodule