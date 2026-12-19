// Self-checking testbench: the eight test points from the project report.
`timescale 1ns/1ps
module knn_classifier_tb;

reg  [7:0] test_x, test_y;
wire       predicted;
integer    errors;

knn_classifier dut (.test_x(test_x), .test_y(test_y), .predicted(predicted));

task check;
    input [7:0] x, y;
    input       expected;
    begin
        test_x = x;
        test_y = y;
        #10;
        if (predicted !== expected) begin
            errors = errors + 1;
            $display("FAIL (%0d, %0d): expected %b, got %b", x, y, expected, predicted);
        end else
            $display("PASS (%0d, %0d): class %b", x, y, predicted);
    end
endtask

initial begin
    $dumpfile("knn.vcd");
    $dumpvars(0, knn_classifier_tb);
    errors = 0;
    check(8'd128, 8'd128, 1'b0);   // exact centre
    check(8'd120, 8'd115, 1'b0);   // near centre
    check(8'd30,  8'd30,  1'b1);   // corner sample
    check(8'd220, 8'd220, 1'b1);   // corner sample
    check(8'd10,  8'd128, 1'b1);   // left edge
    check(8'd128, 8'd250, 1'b1);   // bottom edge
    check(8'd80,  8'd80,  1'b0);   // boundary region
    check(8'd255, 8'd255, 1'b1);   // extreme corner
    if (errors == 0) $display("All 8 tests passed");
    else             $display("%0d of 8 tests failed", errors);
    $finish;
end

endmodule
