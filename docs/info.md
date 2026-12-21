## How it works

The same 12-step iterative CORDIC computes either sine and cosine or the magnitude and direction of a 2D vector. Positive angles run counterclockwise from the positive X axis.

| Mode | Input | Select = 0 | Select = 1 |
| --- | --- | --- | --- |
| 0 rotation | Integer degrees 0 through 360 | Signed sine × 127 | Signed cosine × 127 |
| 1 vectoring | Signed X then signed Y | Unsigned magnitude | Phase low byte |

Rotation accepts a 9-bit angle. The low eight bits go to ui_in and bit 8 goes to uio[2]. Codes 361 through 511 clamp to 360. Decode each result as signed 8-bit two's complement and divide by 127. For example, 270 degrees uses 0x0E and high bit 1. Its sine byte 0x81 means −127 and its cosine byte is 0x00.

Vectoring accepts two's complement coordinates from −128 to 127. Magnitude is in input units. Combine uio[7] as bit 8 with the selected phase byte to obtain an unsigned direction from 0 through 359 degrees. The zero vector returns (0, 0) by convention because its direction is undefined.

### Arithmetic

X and Y are signed 18-bit values with eight fractional bits. The signed 17-bit angle accumulator uses 128 counts per degree. The ROM contains rounded arctangents of powers of two. Each iteration adds or subtracts shifted coordinates using both previous values.

Rotation begins at x = 19743 internal counts, compensating for gain. From above 90 through 270 degrees the core negates that starting value and subtracts 180 degrees from the angle. Above 270 it subtracts 360 degrees. It then steers the residual angle toward zero.

Vectoring negates both coordinates and seeds the phase with 180 degrees when X is negative. It steers Y toward zero, wraps the rounded angle and uses a shift-and-add approximation of 2487/4096 for inverse gain. Coordinate widening before negation avoids overflow for −128.

## How to test

Set the external controller to drive only uio[3:0]. Keep ena high and assert rst_n low through a rising clock edge. Release reset. All controls except result selection are sampled on rising edges.

1. While busy is low, present the angle or X. Set mode, angle high bit and start. The accepting edge is edge 1. Pulse start for one enabled clock, since holding it high through the next idle edge starts another operation.
2. Lower start. In vectoring mode present Y for edge 2. In rotation mode the data input is ignored on this edge.
3. Edges 3 through 14 perform rotations. Busy requests are ignored. Low ena pauses progress. Synchronous reset has priority and aborts any operation.
4. Edge 15 publishes both results. Busy falls, done pulses for one clock and valid stays high until another start is accepted or reset occurs. Select can change without a clock. Read both bytes before starting another transaction.

Example with X = 3 and Y = −4. Drive 0x03 then 0xFC. Expect magnitude 5 and phase about 307 degrees (high bit 1 and low byte 0x33). Allow one count or one degree versus a rounded reference.

## External hardware

A controller supplying the clock, reset, data and control pins is enough. Never drive the upper four bidirectional pins externally. They are outputs even during reset.
