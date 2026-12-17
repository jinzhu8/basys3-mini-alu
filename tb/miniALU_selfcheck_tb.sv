`timescale 1ns / 1ps
// miniALU_selfcheck_tb: self-checking testbench for miniALU.
//
// Unlike a $monitor testbench (which prints values for a human to eyeball),
// this testbench knows the correct answer for every input combination,
// compares it against the DUT automatically, and reports PASS/FAIL.
//
// The input space is small (16 x 16 operands x 2 operations x 2 signs),
// so we can check all 1024 combinations exhaustively.
module miniALU_selfcheck_tb;

    logic [3:0]  op1, op2;
    logic        operation, sign;
    logic [19:0] result;

    miniALU dut (
        .op1       (op1),
        .op2       (op2),
        .operation (operation),
        .sign      (sign),
        .result    (result)
    );

    int errors = 0;
    int checks = 0;

    // Golden model: an independent description of what the ALU should do.
    function automatic logic [19:0] expected(
        input logic [3:0] a, b,
        input logic       operation, sign
    );
        logic [19:0] a20, b20;
        a20 = {16'b0, a};
        b20 = {16'b0, b};
        if (operation == 0)
            return sign ? (a20 - b20) : (a20 + b20);
        else
            return sign ? (a20 >> b) : (a20 << b);
    endfunction

    task automatic check_one(
        input logic [3:0] a, b,
        input logic       operation_in, sign_in
    );
        logic [19:0] exp;
        op1       = a;
        op2       = b;
        operation = operation_in;
        sign      = sign_in;
        #1;  // let combinational logic settle
        exp = expected(a, b, operation_in, sign_in);
        checks++;
        if (result !== exp) begin
            errors++;
            $error("FAIL: op1=%0d op2=%0d operation=%b sign=%b -> result=%0d, expected %0d",
                   a, b, operation_in, sign_in, result, exp);
        end
    endtask

    initial begin
        // Exhaustive sweep of the whole input space.
        for (int a = 0; a < 16; a++)
            for (int b = 0; b < 16; b++)
                for (int op = 0; op < 2; op++)
                    for (int s = 0; s < 2; s++)
                        check_one(a[3:0], b[3:0], op[0], s[0]);

        if (errors == 0)
            $display("PASS: all %0d checks passed", checks);
        else
            $fatal(1, "FAIL: %0d of %0d checks failed", errors, checks);

        $finish;
    end

endmodule
