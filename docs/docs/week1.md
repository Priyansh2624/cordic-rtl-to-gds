# Week 1 — Dual-mode CORDIC

The design shares one shift-and-add datapath between full-circle trigonometry and Cartesian-to-polar conversion. A result selector lets both modes share eight output pins. Each transaction takes 15 enabled rising edges including acceptance. The earliest next acceptance is edge 16, giving a 1.5 microsecond minimum start interval at the target 10 MHz.

## Pinout

| Signal | Direction | Purpose |
| --- | --- | --- |
| ui_in[7:0] | In | Angle low byte or X followed by Y |
| uo_out[7:0] | Out | Selected result byte |
| uio[0] | In | Start pulse |
| uio[1] | In | 0 rotation, 1 vectoring |
| uio[2] | In | Angle bit 8 |
| uio[3] | In | 0 sine or magnitude, 1 cosine or phase |
| uio[4] | Out | Busy |
| uio[5] | Out | Done pulse |
| uio[6] | Out | Result valid |
| uio[7] | Out | Phase bit 8, zero in rotation |
| clk | In | Rising-edge clock |
| rst_n | In | Active-low synchronous reset |
| ena | In | Enable computation |

See [the operating guide](info.md) for numerical formats, timing and examples.

## Local verification

| Test | Coverage | Result |
| --- | --- | --- |
| rotation | All 512 codes, exact cardinal angles, clamping and signed decoding | Pass |
| vectoring | 81 pairs including negative extrema, axes and zero | Pass |
| handshake | Mode switching, result retention, done pulse, pause, ignored busy start, reset mid-operation and output directions | Pass |
| Separate Icarus sweep | All 65,536 signed input pairs | Pass |

[Local cocotb log](local-test.txt) and [vector sweep log](vector-sweep.txt). The largest magnitude error was one count and the largest circular phase error was one degree against rounded references. Circular distance treats 359 and 0 degrees as neighbours.

## Implementation results

All six checks passed on [commit a81f072](https://github.com/Priyansh2624/cordic-rtl-to-gds/commit/a81f072). The [RTL tests](https://github.com/Priyansh2624/cordic-rtl-to-gds/actions/runs/50850547897), [GDS workflow](https://github.com/Priyansh2624/cordic-rtl-to-gds/actions/runs/50850547996) and [documentation build](https://github.com/Priyansh2624/cordic-rtl-to-gds/actions/runs/50850547970) ran on the same revision.

![Six successful GitHub checks for the CORDIC design](images/checks.webp)

### RTL simulation

The three cocotb tests cover rotation, vectoring and the control interface. The workflow finished in 23 seconds. The exhaustive vector sweep runs separately.

![GitHub test summary showing three passing RTL tests](images/rtl.webp)

### Physical implementation

The first 1×1 build stopped during detailed placement with `DPL-0036`. After the tile allocation increased to **1×2**, the SKY130 flow completed. The GDS workflow took 7 minutes 52 seconds, including precheck, gate-level simulation and viewer deployment.

![Successful GDS build and three downstream jobs](images/gds.webp)

### Gate-level verification

The gate-level job ran the same functional checks on the generated netlist. All three passed with zero failures or skips. Across 512 angle codes, the largest rotation error was one output count against the rounded reference.

![Gate-level cocotb results for rotation, vectoring and handshake](images/gate-results.webp)

<details>
<summary>Gate-level job steps and runtime</summary>

![Successful gl_test job with a duration of 57 seconds](images/gate-job.webp)

</details>

### Routed layout

[Explore the interactive layout](https://priyansh2624.github.io/cordic-rtl-to-gds/) · [View the verified revision](https://github.com/Priyansh2624/cordic-rtl-to-gds/tree/a81f072)

![Top view of the routed CORDIC layout with layer controls](images/layout.webp)

## Design lessons

The output selector allows two results to share eight pins. For a phase above 255°, the host also reads uio[7] to recover the ninth bit. The placement failure showed why the physical build matters even after all arithmetic tests pass. Simulation checks the results, while detailed placement checks whether the cells can occupy legal sites in the allocated area.
