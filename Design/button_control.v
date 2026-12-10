`timescale 1ns / 1ps

module button_control #(
    parameter DEBOUNCE_COUNT = 1000000
)(
    input wire clk,
    input wire reset_n,
    input wire btn,
    output reg running
);

    reg sync1;
    reg sync2;
    reg stable_btn;
    reg [31:0] count;

    always @(posedge clk or negedge reset_n) begin

        if (!reset_n) begin
            sync1 <= 0;
            sync2 <= 0;
            stable_btn <= 0;
            count <= 0;
            running <= 0;
        end

        else begin

            // Synchronize button input
            sync1 <= btn;
            sync2 <= sync1;

            // Debounce button
            if (sync2 == stable_btn)
                count <= 0;

            else if (count == DEBOUNCE_COUNT - 1) begin

                stable_btn <= sync2;
                count <= 0;

                // Toggle only when button is pressed
                if (sync2)
                    running <= ~running;

            end

            else
                count <= count + 1;

        end
    end

endmodule