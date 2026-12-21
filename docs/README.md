# Dual-mode CORDIC processor · RTL to GDS

**Priyansh Sarkar** · Verilog · Tiny Tapeout · SKY130

One multiplierless datapath computes sine and cosine or converts Cartesian coordinates to magnitude and phase. The design uses 12 shift-and-add iterations and occupies a **1×2 tile allocation**. Both RTL and gate-level simulation passed all three cocotb tests.

[Explore the interactive layout](https://priyansh2624.github.io/cordic-rtl-to-gds/) · [View the verified revision](https://github.com/Priyansh2624/cordic-rtl-to-gds/tree/a81f072)

![Top view of the routed CORDIC layout with layer controls](docs/images/layout.webp)

## Using the processor

| Mode | Input | Select low | Select high |
| --- | --- | --- | --- |
| Rotation | Whole degrees from 0 to 360 | Signed sine × 127 | Signed cosine × 127 |
| Vectoring | Signed 8-bit X, then Y | Unsigned magnitude | Phase low byte, with bit 8 on uio[7] |

For example, send X = 3 and Y = −4. The vector has length 5 and points about 53° below the positive X axis. The processor reports that direction as 307°. Combine the phase high bit of 1 with the low byte `0x33` to obtain 307.

## Architecture and timing

The [wrapper](src/project.v) maps the pins to the [CORDIC core](src/cordic_core.v). The core uses signed 18-bit coordinates, a signed 17-bit angle accumulator and a [lookup table](src/atan_lut.v) of elementary angles. Rotation drives the remaining angle toward zero. Vectoring drives the Y coordinate toward zero and accumulates the direction.

| Enabled rising edge | Operation |
| --- | --- |
| 1 | Accept start, mode and the angle or X |
| 2 | Sample Y in vectoring mode and initialise the registers |
| 3–14 | Perform one micro-rotation per clock |
| 15 | Publish both results and pulse done |

At the 10 MHz target clock, consecutive starts can be 1.5 µs apart. The result stays valid until reset or the next accepted start. See the [pinout and Week 1 report](docs/week1.md) and [operating guide](docs/info.md).

## Implementation results

All six checks passed on [commit a81f072](https://github.com/Priyansh2624/cordic-rtl-to-gds/commit/a81f072). The [RTL tests](https://github.com/Priyansh2624/cordic-rtl-to-gds/actions/runs/50850547897), [GDS workflow](https://github.com/Priyansh2624/cordic-rtl-to-gds/actions/runs/50850547996) and [documentation build](https://github.com/Priyansh2624/cordic-rtl-to-gds/actions/runs/50850547970) ran on the same revision.

![Six successful GitHub checks for the CORDIC design](docs/images/checks.webp)

### RTL simulation

The three cocotb tests cover rotation, vectoring and the control interface. The workflow finished in 23 seconds. The exhaustive vector sweep runs separately.

![GitHub test summary showing three passing RTL tests](docs/images/rtl.webp)

### Physical implementation

The first 1×1 build stopped during detailed placement with `DPL-0036`. After the tile allocation increased to **1×2**, the SKY130 flow completed. The GDS workflow took 7 minutes 52 seconds, including precheck, gate-level simulation and viewer deployment.

![Successful GDS build and three downstream jobs](docs/images/gds.webp)

### Gate-level verification

The gate-level job ran the same functional checks on the generated netlist. All three passed with zero failures or skips. Across 512 angle codes, the largest rotation error was one output count against the rounded reference.

![Gate-level cocotb results for rotation, vectoring and handshake](docs/images/gate-results.webp)

<details>
<summary>Gate-level job steps and runtime</summary>

![Successful gl_test job with a duration of 57 seconds](docs/images/gate-job.webp)

</details>

## Reproduce the tests

With Python 3, Icarus Verilog and GNU Make installed, run these commands from the repository root.

```sh
python -m pip install -r test/requirements.txt
cd test
make -B
python exhaustive.py
```

The [separate vector sweep](docs/vector-sweep.txt) checked all 65,536 signed input pairs. The maximum errors against rounded references were one magnitude count and one degree of circular phase. See the [test guide](test/README.md) for waveform and gate-level instructions.
