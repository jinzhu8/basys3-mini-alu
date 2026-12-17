`timescale 1ns / 1ps
// sevenSegDigit: encode one decimal digit as active-low seven-segment
// signals for the Basys 3 display. Values above 9 blank the digit.
module sevenSegDigit(
        input logic [3:0] digit,
        output logic [6:0] displayBits
);

        always_comb begin
            case(digit)
                4'd0: displayBits = 7'b100_0000;
                4'd1: displayBits = 7'b111_1001;
                4'd2: displayBits = 7'b010_0100;
                4'd3: displayBits = 7'b011_0000;
                4'd4: displayBits = 7'b001_1001;
                4'd5: displayBits = 7'b001_0010;
                4'd6: displayBits = 7'b000_0010;
                4'd7: displayBits = 7'b111_1000;
                4'd8: displayBits = 7'b000_0000;
                4'd9: displayBits = 7'b001_0000;
                default: displayBits = 7'b111_1111;

            endcase
        end
endmodule
