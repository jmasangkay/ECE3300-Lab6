`timescale 1ns / 1ps

module top_stopwatch #(
    parameter TIMER_COUNT = 1000000,
    parameter DEBOUNCE_COUNT = 1000000,
    parameter REFRESH_COUNT = 100000
)(
    input wire clk,
    input wire reset_n,
    input wire btnC,

    output wire [6:0] seg,
    output wire [7:0] an,
    output wire dp
);

    wire running;
    wire tick;

    wire [3:0] min_tens;
    wire [3:0] min_ones;
    wire [3:0] sec_tens;
    wire [3:0] sec_ones;
    wire [3:0] frac_tens;
    wire [3:0] frac_ones;

    // Button controller
    button_control #(
        .DEBOUNCE_COUNT(DEBOUNCE_COUNT)
    ) U1 (
        .clk(clk),
        .reset_n(reset_n),
        .btn(btnC),
        .running(running)
    );

    // Hundredths of a second timer
    timer #(
        .COUNT_MAX(TIMER_COUNT)
    ) U2 (
        .clk(clk),
        .reset_n(reset_n),
        .enable(running),
        .tick(tick)
    );

    // Stopwatch counter
    stopwatch_counter U3 (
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

    // Seven-segment display driver
    sseg_driver #(
        .REFRESH_COUNT(REFRESH_COUNT)
    ) U4 (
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

endmodule