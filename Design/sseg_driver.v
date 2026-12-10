`timescale 1ns / 1ps

module sseg_driver #(
    parameter REFRESH_COUNT = 100000
)(
    input wire clk,
    input wire reset_n,
    input wire [3:0] min_tens,
    input wire [3:0] min_ones,
    input wire [3:0] sec_tens,
    input wire [3:0] sec_ones,
    input wire [3:0] frac_tens,
    input wire [3:0] frac_ones,
    output reg [6:0] seg,
    output reg [7:0] an,
    output reg dp
);

    reg [31:0] refresh_counter;
    reg [2:0] digit_select;
    reg [3:0] current_digit;

    // Refresh counter
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            refresh_counter <= 0;
            digit_select <= 0;
        end
        else if (refresh_counter == REFRESH_COUNT - 1) begin
            refresh_counter <= 0;

            if (digit_select == 3'd5)
                digit_select <= 0;
            else
                digit_select <= digit_select + 1'b1;
        end
        else begin
            refresh_counter <= refresh_counter + 1'b1;
        end
    end

    // Digit selection and decoding
    always @(*) begin

        an = 8'b11111111;
        dp = 1'b1;
        current_digit = 4'd0;

        case (digit_select)

            3'd0: begin
                an = 8'b11111110;
                current_digit = frac_ones;
            end

            3'd1: begin
                an = 8'b11111101;
                current_digit = frac_tens;
            end

            3'd2: begin
                an = 8'b11111011;
                current_digit = sec_ones;
                dp = 1'b0;
            end

            3'd3: begin
                an = 8'b11110111;
                current_digit = sec_tens;
            end

            3'd4: begin
                an = 8'b11101111;
                current_digit = min_ones;
                dp = 1'b0;
            end

            3'd5: begin
                an = 8'b11011111;
                current_digit = min_tens;
            end

            default: begin
                an = 8'b11111111;
                current_digit = 4'd0;
            end

        endcase

        case (current_digit)

            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;

            default: seg = 7'b1111111;

        endcase

    end

endmodule