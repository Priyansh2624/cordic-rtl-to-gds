"""Optional full vector sweep. Run python exhaustive.py from test/."""
import math
import subprocess
import tempfile
from pathlib import Path

with tempfile.TemporaryDirectory() as tmp:
    binary = str(Path(tmp) / "check")
    subprocess.run(["iverilog", "-g2012", "-s", "exhaustive", "-o", binary,
                    "exhaustive.v", "../src/project.v", "../src/cordic_core.v",
                    "../src/atan_lut.v"], check=True)
    lines = subprocess.check_output(["vvp", binary], text=True).splitlines()
    worst_mag = worst_phase = count = 0
    for line in lines:
        if "$finish" in line:
            continue
        x, y, mag, phase = map(int, line.split())
        assert (x+128)*256+y+128 == count
        count += 1
        assert 0 <= phase < 360
        if x == y == 0:
            assert (mag, phase) == (0, 0)
        worst_mag = max(worst_mag, abs(mag-round(math.hypot(x,y))))
        ref = round(math.degrees(math.atan2(y,x)))
        worst_phase = max(worst_phase, abs((phase-ref+180)%360-180))
    print(f"{count} vectors, max error vs rounded reference: magnitude {worst_mag}, phase {worst_phase} degrees")
    assert count == 65536 and worst_mag <= 1 and worst_phase <= 1
