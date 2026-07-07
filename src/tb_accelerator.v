`timescale 1ns/1ps

module tb_accelerator;
  localparam INPUT_WIDTH = 16;
  localparam ACC_WIDTH = 40;

  reg clk = 1'b0;
  reg rst = 1'b1;
  reg valid_in = 1'b0;

  reg signed [INPUT_WIDTH-1:0] x0;
  reg signed [INPUT_WIDTH-1:0] x1;
  reg signed [INPUT_WIDTH-1:0] x2;
  reg signed [INPUT_WIDTH-1:0] x3;
  reg signed [INPUT_WIDTH-1:0] x4;
  reg signed [INPUT_WIDTH-1:0] x5;
  reg signed [INPUT_WIDTH-1:0] x6;
  reg signed [INPUT_WIDTH-1:0] x7;

  reg signed [INPUT_WIDTH-1:0] w0;
  reg signed [INPUT_WIDTH-1:0] w1;
  reg signed [INPUT_WIDTH-1:0] w2;
  reg signed [INPUT_WIDTH-1:0] w3;
  reg signed [INPUT_WIDTH-1:0] w4;
  reg signed [INPUT_WIDTH-1:0] w5;
  reg signed [INPUT_WIDTH-1:0] w6;
  reg signed [INPUT_WIDTH-1:0] w7;

  reg signed [ACC_WIDTH-1:0] bias;

  wire sequential_valid_out;
  wire parallel_valid_out;
  wire signed [ACC_WIDTH-1:0] sequential_dot_out;
  wire signed [ACC_WIDTH-1:0] parallel_dot_out;
  wire signed [ACC_WIDTH-1:0] sequential_data_out;
  wire signed [ACC_WIDTH-1:0] parallel_data_out;

  always #5 clk = ~clk;

  sequential_mac #(
    .INPUT_WIDTH(INPUT_WIDTH),
    .ACC_WIDTH(ACC_WIDTH),
    .VECTOR_LENGTH(8)
  ) sequential_dut (
    .clk(clk),
    .rst(rst),
    .valid_in(valid_in),
    .x0(x0), .x1(x1), .x2(x2), .x3(x3),
    .x4(x4), .x5(x5), .x6(x6), .x7(x7),
    .w0(w0), .w1(w1), .w2(w2), .w3(w3),
    .w4(w4), .w5(w5), .w6(w6), .w7(w7),
    .bias(bias),
    .valid_out(sequential_valid_out),
    .data_out(sequential_dot_out)
  );

  parallel_tree #(
    .INPUT_WIDTH(INPUT_WIDTH),
    .ACC_WIDTH(ACC_WIDTH)
  ) parallel_dut (
    .clk(clk),
    .rst(rst),
    .valid_in(valid_in),
    .x0(x0), .x1(x1), .x2(x2), .x3(x3),
    .x4(x4), .x5(x5), .x6(x6), .x7(x7),
    .w0(w0), .w1(w1), .w2(w2), .w3(w3),
    .w4(w4), .w5(w5), .w6(w6), .w7(w7),
    .bias(bias),
    .valid_out(parallel_valid_out),
    .data_out(parallel_dot_out)
  );

  relu_activation #(.DATA_WIDTH(ACC_WIDTH)) sequential_relu (
    .data_in(sequential_dot_out),
    .data_out(sequential_data_out)
  );

  relu_activation #(.DATA_WIDTH(ACC_WIDTH)) parallel_relu (
    .data_in(parallel_dot_out),
    .data_out(parallel_data_out)
  );

  initial begin
    $dumpfile("src/simulation.vcd");
    $dumpvars(0, tb_accelerator);

    x0 = 16'sd3;  x1 = -16'sd1; x2 = 16'sd2;  x3 = 16'sd4;
    x4 = -16'sd2; x5 = 16'sd5;  x6 = 16'sd1;  x7 = -16'sd3;

    w0 = 16'sd2;  w1 = 16'sd6;  w2 = -16'sd1; w3 = 16'sd3;
    w4 = 16'sd4;  w5 = -16'sd2; w6 = 16'sd7;  w7 = 16'sd1;

    bias = 40'sd5;

    repeat (2) @(posedge clk);
    rst = 1'b0;

    @(posedge clk);
    valid_in = 1'b1;
    @(posedge clk);
    valid_in = 1'b0;

    wait (parallel_valid_out);
    $display("parallel raw output  = %0d", parallel_dot_out);
    $display("parallel relu output = %0d", parallel_data_out);

    wait (sequential_valid_out);
    $display("sequential raw output  = %0d", sequential_dot_out);
    $display("sequential relu output = %0d", sequential_data_out);

    if (parallel_dot_out !== sequential_dot_out) begin
      $fatal(1, "dot product mismatch: sequential=%0d parallel=%0d", sequential_dot_out, parallel_dot_out);
    end

    if (parallel_data_out !== sequential_data_out) begin
      $fatal(1, "relu output mismatch: sequential=%0d parallel=%0d", sequential_data_out, parallel_data_out);
    end

    $display("PASS accelerator comparison");
    #20;
    $finish;
  end
endmodule
