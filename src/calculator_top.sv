`timescale 1ns / 1ps
// calculator_top: top level for the Basys 3 board.
//
// Switches set the two 4-bit operands and the operation/sign select;
// the ALU result is converted to four decimal digits, encoded for the
// seven-segment display, and multiplexed onto the display by seg_driver
// (provided with the lab).
module calculator_top(
    input logic clk,
    input logic [3:0] op1,
    input logic [3:0] op2,
    input logic operation,
    input logic sign,
    output logic [6:0] segBits,
    output logic [3:0] trigger
    );

    logic [19:0] result;
    logic [3:0]  numberBits  [0:3];
    logic [6:0]  displayBits [0:3];

    miniALU alu(
        .op1 (op1),
        .op2 (op2),
        .operation (operation),
        .sign (sign),
        .result (result)
    );
    displayEncoder dis(
        .result (result),
        .numberBits(numberBits)
    );
    sevenSegDigit digit0(
        .digit(numberBits[0]),
        .displayBits(displayBits[0])
    );
    sevenSegDigit digit1(
        .digit(numberBits[1]),
        .displayBits(displayBits[1])
    );
    sevenSegDigit digit2(
        .digit(numberBits[2]),
        .displayBits(displayBits[2])
    );
    sevenSegDigit digit3(
        .digit(numberBits[3]),
        .displayBits(displayBits[3])
    );
    seg_driver DUT0 (
        .displayBits(displayBits),
        .clk(clk),
        .trigger(trigger),
        .segBits(segBits)
    );

endmodule
