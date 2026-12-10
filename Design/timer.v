`timescale 1ns / 1ps

module timer #(
    parameter COUNT_MAX = 1000000
)(
    input wire clk,
    input wire reset_n,
    input wire enable,
    output wire tick
);

    reg [31:0] count;

    assign tick = enable && (count == COUNT_MAX - 1);

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            count <= 0;
        else if (enable) begin
            if (tick)
                count <= 0;
            else
                count <= count + 1;
        end
    end

endmodule