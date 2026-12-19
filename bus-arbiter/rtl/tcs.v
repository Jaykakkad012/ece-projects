module tcs (
    input        clk,
    input        reset,
    input  [3:0] req,
    output reg [3:0] grant
);

reg [3:0] next_grant;

// Combinational priority and bus parking logic
always @(*) begin

    if (req[3])
        next_grant = 4'b1000;       // Master 3: highest priority

    else if (req[2])
        next_grant = 4'b0100;       // Master 2

    else if (req[1])
        next_grant = 4'b0010;       // Master 1

    else if (req[0])
        next_grant = 4'b0001;       // Master 0

    else
        next_grant = grant;         // Bus parking
end

// Synchronous grant update
always @(posedge clk) begin

    if (reset)
        grant <= 4'b0001;            // Park on Master 0

    else
        grant <= next_grant;

end

endmodule
