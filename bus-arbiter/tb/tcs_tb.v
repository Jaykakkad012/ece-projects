`timescale 1ns/1ps

module tcs_tb;

reg clk;
reg reset;
reg [3:0] req;
wire [3:0] grant;

reg [3:0] expected_grant;
integer i;
integer errors;

tcs dut (
    .clk(clk),
    .reset(reset),
    .req(req),
    .grant(grant)
);

initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
end

function [3:0] expected_value;
    input [3:0] request;
    input [3:0] previous_grant;

    begin
        if (request[3])
            expected_value = 4'b1000;
        else if (request[2])
            expected_value = 4'b0100;
        else if (request[1])
            expected_value = 4'b0010;
        else if (request[0])
            expected_value = 4'b0001;
        else
            expected_value = previous_grant;
    end
endfunction

initial begin

    errors = 0;
    req = 4'b0000;
    reset = 1'b1;

    $display("========================================");
    $display("       BUS ARBITER SELF-CHECKING TB");
    $display("========================================");

    @(posedge clk);
    #1;

    if (grant !== 4'b0001) begin
        $display("FAIL: Reset | Grant = %b | Expected = 0001", grant);
        errors = errors + 1;
    end
    else begin
        $display("PASS: Reset | Grant = %b", grant);
    end

    reset = 1'b0;

    $display("");
    $display("Testing all 16 request combinations...");

    expected_grant = grant;

    for (i = 0; i < 16; i = i + 1) begin

        @(negedge clk);
        req = i[3:0];

        expected_grant = expected_value(req, expected_grant);

        @(posedge clk);
        #1;

        if (grant !== expected_grant) begin
            $display("FAIL: req=%b | grant=%b | expected=%b",
                     req, grant, expected_grant);
            errors = errors + 1;
        end
        else begin
            $display("PASS: req=%b | grant=%b",
                     req, grant);
        end

        if ((grant != 4'b0001) &&
            (grant != 4'b0010) &&
            (grant != 4'b0100) &&
            (grant != 4'b1000)) begin

            $display("FAIL: One-hot violation | grant=%b", grant);
            errors = errors + 1;
        end

    end

    $display("");
    $display("Testing bus parking...");

    @(negedge clk);
    req = 4'b0100;

    @(posedge clk);
    #1;

    if (grant !== 4'b0100) begin
        $display("FAIL: M2 grant | grant=%b | expected=0100", grant);
        errors = errors + 1;
    end
    else begin
        $display("PASS: M2 granted | grant=%b", grant);
    end

    @(negedge clk);
    req = 4'b0000;

    @(posedge clk);
    #1;

    if (grant !== 4'b0100) begin
        $display("FAIL: Bus parking | grant=%b | expected=0100", grant);
        errors = errors + 1;
    end
    else begin
        $display("PASS: Bus parking | grant remains %b", grant);
    end

    $display("");
    $display("Testing synchronous grant update...");

    @(negedge clk);
    req = 4'b0010;

    #2;

    if (grant !== 4'b0100) begin
        $display("FAIL: Grant changed before clock | grant=%b", grant);
        errors = errors + 1;
    end
    else begin
        $display("PASS: Grant unchanged before clock");
    end

    @(posedge clk);
    #1;

    if (grant !== 4'b0010) begin
        $display("FAIL: Synchronous update | grant=%b | expected=0010", grant);
        errors = errors + 1;
    end
    else begin
        $display("PASS: Synchronous update | grant=%b", grant);
    end

    $display("");
    $display("========================================");

    if (errors == 0) begin
        $display("        ALL TESTS PASSED");
    end
    else begin
        $display("        TESTS FAILED");
        $display("        Total Errors = %0d", errors);
    end

    $display("========================================");

    $finish;

end

endmodule
