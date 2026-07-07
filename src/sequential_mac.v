module sequential_mac #(
  parameter INPUT_WIDTH = 16,
  parameter ACC_WIDTH = 40,
  parameter VECTOR_LENGTH = 8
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
  reg busy;
  reg [3:0] element_index;
  reg signed [INPUT_WIDTH-1:0] x_reg [0:VECTOR_LENGTH-1];
  reg signed [INPUT_WIDTH-1:0] w_reg [0:VECTOR_LENGTH-1];
  reg signed [ACC_WIDTH-1:0] accumulator;
  wire signed [(2*INPUT_WIDTH)-1:0] product_now;

  assign product_now = x_reg[element_index] * w_reg[element_index];

  always @(posedge clk) begin
    if (rst) begin
      busy <= 1'b0;
      element_index <= 4'd0;
      accumulator <= {ACC_WIDTH{1'b0}};
      data_out <= {ACC_WIDTH{1'b0}};
      valid_out <= 1'b0;
    end else begin
      valid_out <= 1'b0;

      if (valid_in && !busy) begin
        x_reg[0] <= x0; x_reg[1] <= x1; x_reg[2] <= x2; x_reg[3] <= x3;
        x_reg[4] <= x4; x_reg[5] <= x5; x_reg[6] <= x6; x_reg[7] <= x7;
        w_reg[0] <= w0; w_reg[1] <= w1; w_reg[2] <= w2; w_reg[3] <= w3;
        w_reg[4] <= w4; w_reg[5] <= w5; w_reg[6] <= w6; w_reg[7] <= w7;
        accumulator <= bias;
        element_index <= 4'd0;
        busy <= 1'b1;
      end else if (busy) begin
        if (element_index == VECTOR_LENGTH - 1) begin
          accumulator <= accumulator + product_now;
          data_out <= accumulator + product_now;
          valid_out <= 1'b1;
          element_index <= 4'd0;
          busy <= 1'b0;
        end else begin
          accumulator <= accumulator + product_now;
          element_index <= element_index + 1'b1;
        end
      end
    end
  end
endmodule
