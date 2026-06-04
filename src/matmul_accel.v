module matmul_accel(
  input logic clk,
  input logic reset,
  input logic start,
  input logic signed [15:0] a00, a01, a10, a11,
  input logic signed [15:0] b00, b01, b10, b11,
  output logic done,
  output logic signed [31:0] c00, c01, c10, c11
);
  always_ff @(posedge clk) begin
    if (reset) begin
      done <= 1'b0;
      c00 <= 0; c01 <= 0; c10 <= 0; c11 <= 0;
    end else begin
      done <= 1'b0;
      if (start) begin
        c00 <= a00*b00 + a01*b10;
        c01 <= a00*b01 + a01*b11;
        c10 <= a10*b00 + a11*b10;
        c11 <= a10*b01 + a11*b11;
        done <= 1'b1;
      end
    end
  end
endmodule
