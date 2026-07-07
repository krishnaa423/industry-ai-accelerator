from pathlib import Path
import sys

import matplotlib.pyplot as plt

sys.path.insert(0, str(Path(__file__).resolve().parent / "_vendor"))
from vcdvcd import VCDVCD


ROOT_DIR = Path(__file__).resolve().parent.parent
VCD_PATH = ROOT_DIR / "src" / "simulation.vcd"
PLOT_PATH = ROOT_DIR / "plots" / "latency_comparison.png"


def binary_to_signed(value):
    if value in {"x", "z", "X", "Z"}:
        return 0
    if len(value) == 1:
        return int(value, 2)
    unsigned_value = int(value, 2)
    sign_bit = 1 << (len(value) - 1)
    if unsigned_value & sign_bit:
        return unsigned_value - (1 << len(value))
    return unsigned_value


def extract_series(vcd_data, signal_name):
    signal = vcd_data[signal_name]
    times = [time for time, _ in signal.tv]
    values = [binary_to_signed(value) for _, value in signal.tv]
    return times, values


def annotate_transitions(axis, times, values, color):
    for index in range(1, len(values)):
        if values[index] == values[index - 1]:
            continue
        axis.annotate(
            str(values[index]),
            (times[index], values[index]),
            xytext=(4, 6),
            textcoords="offset points",
            fontsize=8,
            color=color,
            fontweight="bold",
        )


def main():
    vcd_data = VCDVCD(str(VCD_PATH))

    clk_times, clk_values = extract_series(vcd_data, "tb_accelerator.clk")
    sequential_valid_times, sequential_valid_values = extract_series(
        vcd_data, "tb_accelerator.sequential_valid_out"
    )
    sequential_data_times, sequential_data_values = extract_series(
        vcd_data, "tb_accelerator.sequential_data_out[39:0]"
    )
    parallel_valid_times, parallel_valid_values = extract_series(
        vcd_data, "tb_accelerator.parallel_valid_out"
    )
    parallel_data_times, parallel_data_values = extract_series(
        vcd_data, "tb_accelerator.parallel_data_out[39:0]"
    )

    figure, axes = plt.subplots(3, 1, figsize=(12, 8), sharex=True)

    axes[0].step(clk_times, clk_values, where="post", color="black", linewidth=1.5)
    axes[0].set_ylabel("clk")
    axes[0].set_ylim(-0.2, 1.2)
    axes[0].grid(True, alpha=0.3)
    axes[0].set_title("Sequential MAC vs Parallel Adder Tree Latency")

    axes[1].step(
        sequential_valid_times,
        sequential_valid_values,
        where="post",
        color="tab:blue",
        linewidth=1.5,
        label="sequential valid_out",
    )
    axes[1].step(
        sequential_data_times,
        sequential_data_values,
        where="post",
        color="tab:orange",
        linewidth=2,
        label="sequential data_out",
    )
    annotate_transitions(
        axes[1], sequential_data_times, sequential_data_values, "tab:orange"
    )
    axes[1].set_ylabel("sequential")
    axes[1].grid(True, alpha=0.3)
    axes[1].legend(loc="upper left")

    axes[2].step(
        parallel_valid_times,
        parallel_valid_values,
        where="post",
        color="tab:green",
        linewidth=1.5,
        label="parallel valid_out",
    )
    axes[2].step(
        parallel_data_times,
        parallel_data_values,
        where="post",
        color="tab:red",
        linewidth=2,
        label="parallel data_out",
    )
    annotate_transitions(axes[2], parallel_data_times, parallel_data_values, "tab:red")
    axes[2].set_ylabel("parallel")
    axes[2].set_xlabel("time (simulation units)")
    axes[2].grid(True, alpha=0.3)
    axes[2].legend(loc="upper left")

    figure.tight_layout()
    PLOT_PATH.parent.mkdir(parents=True, exist_ok=True)
    figure.savefig(PLOT_PATH, dpi=200)


if __name__ == "__main__":
    main()
