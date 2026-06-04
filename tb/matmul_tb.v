module matmul_tb;
  logic clk = 0, reset = 1, start = 0, done;
  logic signed [31:0] c00, c01, c10, c11;
  always #5 clk = ~clk;

  matmul_accel dut(
    .clk(clk), .reset(reset), .start(start),
    .a00(16'sd1), .a01(16'sd2), .a10(16'sd3), .a11(16'sd4),
    .b00(16'sd5), .b01(16'sd6), .b10(16'sd7), .b11(16'sd8),
    .done(done), .c00(c00), .c01(c01), .c10(c10), .c11(c11)
  );

  initial begin
    repeat (2) @(negedge clk);
    reset = 0; start = 1;
    @(negedge clk); start = 0;
    if (!done) $fatal(1, "done did not pulse");
    if (c00 !== 19 || c01 !== 22 || c10 !== 43 || c11 !== 50) $fatal(1, "bad product");
    $display("PASS matmul_accel");
    $finish;
  end
endmodule
