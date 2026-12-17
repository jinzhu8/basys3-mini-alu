`timescale 1ns / 1ps
// miniALU: combinational ALU for two 4-bit operands.
//
//   operation = 0, sign = 0 : result = op1 + op2   (add)
//   operation = 0, sign = 1 : result = op1 - op2   (subtract)
//   operation = 1, sign = 0 : result = op1 << op2  (shift left)
//   operation = 1, sign = 1 : result = op1 >> op2  (shift right)
//
// The result is widened to 20 bits for the decimal display path.
module miniALU(
    input logic [3:0] op1,
    input logic [3:0] op2,
    input logic operation,
    input logic sign,
    output logic [19:0] result
    );

    always_comb begin
        if (operation == 1) begin
            if (sign == 1) begin
                result = op1 >> op2;
            end
            else begin
                result = op1 << op2;
            end
        end
        else begin
            if (sign == 1) begin
                result = op1 - op2;
            end
            else begin
                result = op1 + op2;
            end
        end
    end
endmodule
