module parallel_tree #(
  parameter INPUT_WIDTH = 16,
  parameter ACC_WIDTH = 40
) (
  input  wire                         clk,
  input  wire                         rst,
  input  wire                         valid_in,
  input  wire signed [INPUT_WIDTH-1:0] x0,
  input  wire signed [INPUT_WIDTH-1:0] x1,
  input  wire signed [INPUT_WIDTH-1:0] x2,
  input  wire signed [INPUT_WIDTH-1:0] x3,
  input  wire signed [INPUT_WIDTH-1:0] x4,
  input  wire signed [INPUT_WIDTH-1:0] x5,
  input  wire signed [INPUT_WIDTH-1:0] x6,
  input  wire signed [INPUT_WIDTH-1:0] x7,
  input  wire signed [INPUT_WIDTH-1:0] w0,
  input  wire signed [INPUT_WIDTH-1:0] w1,
  input  wire signed [INPUT_WIDTH-1:0] w2,
  input  wire signed [INPUT_WIDTH-1:0] w3,
  input  wire signed [INPUT_WIDTH-1:0] w4,
  input  wire signed [INPUT_WIDTH-1:0] w5,
  input  wire signed [INPUT_WIDTH-1:0] w6,
  input  wire signed [INPUT_WIDTH-1:0] w7,
  input  wire signed [ACC_WIDTH-1:0]   bias,
  output reg                          valid_out,
  output reg signed [ACC_WIDTH-1:0]   data_out
);
  reg stage1_valid;
  reg stage2_valid;
  reg stage3_valid;

  reg signed [31:0] product0;
  reg signed [31:0] product1;
  reg signed [31:0] product2;
  reg signed [31:0] product3;
  reg signed [31:0] product4;
  reg signed [31:0] product5;
  reg signed [31:0] product6;
  reg signed [31:0] product7;

  reg signed [ACC_WIDTH-1:0] sum0;
  reg signed [ACC_WIDTH-1:0] sum1;
  reg signed [ACC_WIDTH-1:0] sum2;
  reg signed [ACC_WIDTH-1:0] sum3;

  reg signed [ACC_WIDTH-1:0] partial0;
  reg signed [ACC_WIDTH-1:0] partial1;

  reg signed [ACC_WIDTH-1:0] bias_pipe1;
  reg signed [ACC_WIDTH-1:0] bias_pipe2;
  reg signed [ACC_WIDTH-1:0] bias_pipe3;

  always @(posedge clk) begin
    if (rst) begin
      stage1_valid <= 1'b0;
      stage2_valid <= 1'b0;
      stage3_valid <= 1'b0;
      valid_out <= 1'b0;
      data_out <= {ACC_WIDTH{1'b0}};
    end else begin
      valid_out <= 1'b0;

      stage1_valid <= valid_in;
      stage2_valid <= stage1_valid;
      stage3_valid <= stage2_valid;

      if (valid_in) begin
        product0 <= x0 * w0;
        product1 <= x1 * w1;
        product2 <= x2 * w2;
        product3 <= x3 * w3;
        product4 <= x4 * w4;
        product5 <= x5 * w5;
        product6 <= x6 * w6;
        product7 <= x7 * w7;
        bias_pipe1 <= bias;
      end

      if (stage1_valid) begin
        sum0 <= product0 + product1;
        sum1 <= product2 + product3;
        sum2 <= product4 + product5;
        sum3 <= product6 + product7;
        bias_pipe2 <= bias_pipe1;
      end

      if (stage2_valid) begin
        partial0 <= sum0 + sum1;
        partial1 <= sum2 + sum3;
        bias_pipe3 <= bias_pipe2;
      end

      if (stage3_valid) begin
        data_out <= partial0 + partial1 + bias_pipe3;
        valid_out <= 1'b1;
      end
    end
  end
endmodule
