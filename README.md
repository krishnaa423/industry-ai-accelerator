# Tiny Matrix-Multiply Accelerator

Streaming Verilog matrix multiply block for a portfolio AI accelerator example.

## Result

`src/matmul_accel.v` computes a 2x2 integer matrix product with an explicit
start/done handshake. The test bench checks the output against a known product.

## Run

```bash
iverilog -g2012 -o build/matmul_tb src/matmul_accel.v tb/matmul_tb.v
vvp build/matmul_tb
```
