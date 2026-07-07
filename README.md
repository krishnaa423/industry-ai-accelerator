# AI Accelerator: Sequential MAC vs Parallel Adder Tree

This project compares two small Verilog accelerator building blocks for a single perceptron-style operation:

$$
y = \mathrm{ReLU}(W x + b)
$$

The full neural-network layer version is matrix-vector multiplication, but this repository focuses on one 8-element dot product lane so the latency tradeoff is easy to see in simulation and waveforms.

## Project Overview

The goal is to show how hardware latency changes when the same math is mapped in two different ways:

- A sequential multiply-accumulate path that reuses one multiplier and one accumulator across multiple cycles
- A spatially parallel path that spends more hardware to reduce latency with parallel multipliers and an adder tree

Both designs compute the same 8-element dot product with a bias term, then pass the result through a ReLU activation. The testbench drives both modules with the same signed inputs and checks that they produce the same mathematical result.

## Architecture Comparison

For one output neuron, the raw dot product is:

$$
z = \sum_{i=0}^{N-1} w_i x_i + b
$$

and the activation is:

$$
y = \mathrm{ReLU}(z) = \max(0, z)
$$

### Sequential MAC

The sequential baseline evaluates one product per cycle and accumulates it into a running sum:

$$
z_k = z_{k-1} + w_k x_k
$$

For an input length of $N$, the latency scales linearly:

$$
T_{\mathrm{sequential}} = O(N)
$$

For this repository, $N = 8$, so the sequential module takes 8 MAC-style update cycles before the final result is ready.

### Parallel Adder Tree

The parallel design computes all products at once:

$$
p_i = w_i x_i
$$

and then reduces them through a balanced tree:

$$
z = (((p_0 + p_1) + (p_2 + p_3)) + ((p_4 + p_5) + (p_6 + p_7))) + b
$$

The reduction depth grows with the logarithm of the vector length:

$$
T_{\mathrm{parallel}} = O(\log_2 N)
$$

For $N = 8$, the adder tree has depth 3 after the parallel multiplication stage, so it settles in fewer cycles than the sequential baseline.

## Implemented Modules

- `src/sequential_mac.v`
  Baseline 8-cycle dot-product engine using a reused accumulator path
- `src/parallel_tree.v`
  Eight parallel multipliers followed by a pipelined 3-level adder tree
- `src/relu_activation.v`
  Combinational ReLU block
- `src/tb_accelerator.v`
  Side-by-side verification testbench with VCD dumping and output checks
- `src/generate_plots.py`
  Python script that reads the VCD file and produces an annotated latency plot

## The Waveforms

![Waveform Comparison](plots/latency_comparison.png)

The waveform image compares `clk`, `valid_out`, and `data_out` for both implementations. The data transitions are annotated with decimal values so the timing and the final result are easy to inspect. The key visual takeaway is that the parallel tree reaches its valid output earlier than the sequential MAC while still matching the same final ReLU result.

## What The Simulation Proves

The current testbench uses a fixed signed input vector, weight vector, and bias term. Both implementations produce the same raw dot-product result and the same post-ReLU output. That gives a clean apples-to-apples latency comparison:

- Same arithmetic
- Same inputs
- Same output
- Different cycle count

This is the core hardware idea behind spending more area to reduce latency in accelerator datapaths.

## Repository Layout

- `src/`
  Verilog sources, simulation artifact, local Python dependency vendor folder, and plot script
- `plots/`
  Generated waveform image
- `docs/`
  Reserved for supplementary writeups

## Reproduce Locally

Compile the Verilog:

```bash
iverilog -o src/sim.vvp src/tb_accelerator.v src/sequential_mac.v src/parallel_tree.v src/relu_activation.v
```

Run the simulation:

```bash
vvp src/sim.vvp
```

Generate the waveform plot:

```bash
python3 src/generate_plots.py
```

After those steps, the main outputs are:

- `src/simulation.vcd`
- `plots/latency_comparison.png`

## Why This Matters

In AI hardware, the same mathematical layer can be mapped into very different datapaths depending on the design goal:

- If area and reuse matter most, a sequential MAC is simple and compact
- If latency matters more, spatial parallelism plus reduction trees can cut the critical processing time significantly

This project is a small, readable demonstration of that tradeoff in plain Verilog with a simulation-backed visual result.
