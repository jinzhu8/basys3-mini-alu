`timescale 1ns / 1ps
// displayEncoder: split the 20-bit binary result into four decimal digits.
// numberBits[3] is the thousands digit, numberBits[0] is the ones digit.
module displayEncoder(
        input logic [19:0] result,
        output logic [3:0] numberBits [0:3]
    );
        assign numberBits[3] = (result/1000) % 10;
        assign numberBits[2] = (result/100) % 10;
        assign numberBits[1] = (result/10) % 10;
        assign numberBits[0] = result % 10;

endmodule
