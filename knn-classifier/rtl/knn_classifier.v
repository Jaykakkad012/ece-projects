`timescale 1ns/1ps
// K-nearest neighbour classifier: 2 features, 8 bits each, binary class.
// Fully combinational. Manhattan distance, K = 3, 11 fixed training samples.
module knn_classifier (
    input  [7:0] test_x,
    input  [7:0] test_y,
    output reg   predicted
);

parameter N   = 11;
parameter K   = 3;
parameter INF = 9'd511;   // larger than the maximum distance of 510

reg [7:0] train_x [0:N-1];
reg [7:0] train_y [0:N-1];
reg       train_c [0:N-1];

reg [8:0] dist      [0:N-1];
reg [8:0] dist_work [0:N-1];

reg [2:0] class0;
reg [2:0] class1;
reg [8:0] min_value;

integer i;
integer j, m;
integer min_index;

initial begin
    // Centre region: class 0
    train_x[0]  = 8'd128; train_y[0]  = 8'd128; train_c[0]  = 0;
    train_x[1]  = 8'd100; train_y[1]  = 8'd120; train_c[1]  = 0;
    train_x[2]  = 8'd150; train_y[2]  = 8'd110; train_c[2]  = 0;
    // Corners: class 1
    train_x[3]  = 8'd30;  train_y[3]  = 8'd30;  train_c[3]  = 1;
    train_x[4]  = 8'd220; train_y[4]  = 8'd220; train_c[4]  = 1;
    train_x[5]  = 8'd30;  train_y[5]  = 8'd220; train_c[5]  = 1;
    train_x[6]  = 8'd220; train_y[6]  = 8'd30;  train_c[6]  = 1;
    // Edge midpoints: class 1
    train_x[7]  = 8'd10;  train_y[7]  = 8'd128; train_c[7]  = 1;
    train_x[8]  = 8'd128; train_y[8]  = 8'd10;  train_c[8]  = 1;
    train_x[9]  = 8'd245; train_y[9]  = 8'd128; train_c[9]  = 1;
    train_x[10] = 8'd128; train_y[10] = 8'd245; train_c[10] = 1;
end

// Distance to every training sample: |x - xi| + |y - yi|
always @(*) begin
    for (i = 0; i < N; i = i + 1) begin
        if (test_x > train_x[i])
            dist[i] = test_x - train_x[i];
        else
            dist[i] = train_x[i] - test_x;

        if (test_y > train_y[i])
            dist[i] = dist[i] + (test_y - train_y[i]);
        else
            dist[i] = dist[i] + (train_y[i] - test_y);
    end
end

// Pick the minimum K times, then vote
always @(*) begin
    for (m = 0; m < N; m = m + 1)
        dist_work[m] = dist[m];

    class0 = 0;
    class1 = 0;

    for (j = 0; j < K; j = j + 1) begin
        min_value = INF;
        min_index = 0;
        for (m = 0; m < N; m = m + 1) begin
            if (dist_work[m] < min_value) begin
                min_value = dist_work[m];
                min_index = m;
            end
        end
        if (train_c[min_index] == 0)
            class0 = class0 + 1;
        else
            class1 = class1 + 1;
        dist_work[min_index] = INF;   // do not select it again
    end

    if (class1 > class0)
        predicted = 1;
    else
        predicted = 0;
end

endmodule
