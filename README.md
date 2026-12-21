# Dual-mode CORDIC for Tiny Tapeout SKY130

One iterative datapath computes sine and cosine or converts a signed Cartesian vector into magnitude and phase. The core reuses two coordinate shifters and an angle lookup table for twelve rotations.

| Mode | Input | Result with select low | Result with select high |
| --- | --- | --- | --- |
| Rotation | 0–360° in whole degrees | Signed sine × 127 | Signed cosine × 127 |
| Vectoring | Signed 8-bit X followed by Y | Unsigned magnitude | Phase low byte, with bit 8 on uio[7] |

## Try a vector

After synchronous reset, keep ena high. Set mode and start high with X = 3. On the next edge, lower start and supply Y = −4 (0xFC). On the 15th enabled rising edge, counting the start edge as 1, done pulses and valid goes high. Expect magnitude 5 and phase about 307°. With select high the low byte is 0x33 and the phase high bit is 1.

Read the [pinout and verification summary](docs/week1.md) and [operating guide](docs/info.md) before connecting hardware. Only drive uio[3:0] externally.

## Implementation

| File | Role |
| --- | --- |
| [project.v](src/project.v) | Tiny Tapeout wrapper and result selection |
| [cordic_core.v](src/cordic_core.v) | Control, quadrant correction, rotations and scaling |
| [atan_lut.v](src/atan_lut.v) | Twelve elementary angles in 1/128 degree units |
| [info.yaml](info.yaml) | Pin assignments, sources and top module |
| [config.json](src/config.json) | Physical design settings for a 100 ns clock |

## Verification

The [test guide](test/README.md) covers cocotb, a separate exhaustive vector sweep and waveform inspection. Local RTL results are under docs. The [GitHub Actions runs](https://github.com/Priyansh2624/cordic-rtl-to-gds/actions) track repository checks. The 10 MHz clock and 1×1 tile are targets pending physical verification.

Built from the [Tiny Tapeout Verilog template](https://github.com/TinyTapeout/ttsky-verilog-template). See [LICENSE](LICENSE).
