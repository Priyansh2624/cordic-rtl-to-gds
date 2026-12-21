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

## GitHub evidence

Pending. Add the actual test, GDS and docs run links and screenshots after pushing. Record area, timing, any fixes and your own learning here. The 1×1 tile and 10 MHz are targets pending physical verification.
