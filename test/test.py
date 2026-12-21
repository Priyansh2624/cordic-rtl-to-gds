import math
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, Timer


async def tick(d, n=1):
    await ClockCycles(d.clk, n)
    await FallingEdge(d.clk)


def status(d):
    assert int(d.uio_oe.value) == 0xf0
    return (int(d.uio_out.value) >> 4) & 7  # valid, done, busy


async def setup(d):
    d.ena.value = 1
    d.rst_n.value = 0
    d.ui_in.value = d.uio_in.value = 0
    cocotb.start_soon(Clock(d.clk, 100, "ns").start())
    await tick(d, 2)
    assert status(d) == 0 and int(d.uo_out.value) == 0
    d.rst_n.value = 1


def signed(v):
    return v-256 if v >= 128 else v


async def compute(d, a, b=None):
    vector = b is not None
    d.uio_in.value = 3 if vector else 1 | ((a >> 8) << 2)
    d.ui_in.value = a & 255
    await tick(d)
    assert status(d) == 1
    d.uio_in.value = 0
    d.ui_in.value = b & 255 if vector else 0
    await tick(d, 13)
    assert status(d) == 1
    await tick(d)
    assert status(d) == 6
    first = int(d.uo_out.value)
    d.uio_in.value = 8
    await Timer(25, "ns")
    second = int(d.uo_out.value)
    high = int(d.uio_out.value) >> 7
    if vector:
        return first, second + 256*high
    assert high == 0
    return signed(first), signed(second)


@cocotb.test()
async def rotation(d):
    await setup(d)
    worst = 0
    for angle in range(512):
        got = await compute(d, angle)
        rad = math.radians(min(angle, 360))
        ref = tuple(round(127*f(rad)) for f in (math.sin, math.cos))
        error = max(abs(x-y) for x, y in zip(got, ref))
        assert error <= 1, (angle, got, ref)
        if angle % 90 == 0:
            assert got == ref
        worst = max(error, worst)
    d._log.info("512 angle codes, maximum error %d counts", worst)


@cocotb.test()
async def vectoring(d):
    await setup(d)
    for x in [-128, -100, -3, -1, 0, 1, 3, 4, 127]:
        for y in [-128, -100, -4, -1, 0, 1, 3, 4, 127]:
            m, p = await compute(d, x, y)
            assert abs(m-round(math.hypot(x, y))) <= 1
            ref = round(math.degrees(math.atan2(y, x)))
            assert p < 360 and abs((p-ref+180)%360-180) <= 1
            if x == y == 0:
                assert (m, p) == (0, 0)


@cocotb.test()
async def handshake(d):
    await setup(d)
    assert await compute(d, 270) == (-127, 0)
    await tick(d, 1)
    assert status(d) == 4
    d.uio_in.value = 0
    await tick(d, 2)
    assert status(d) == 4 and signed(int(d.uo_out.value)) == -127
    assert await compute(d, 3, 4) == (5, 53)
    d.ui_in.value = 90
    d.uio_in.value = 1
    await tick(d)
    d.ena.value = 0
    d.ui_in.value = 0
    await tick(d, 4)
    assert status(d) == 1
    d.ena.value = 1
    d.uio_in.value = 3  # extra start while busy must be ignored
    await tick(d, 2)
    d.uio_in.value = 0
    await tick(d, 11)
    assert status(d) == 1
    await tick(d)
    assert status(d) == 6 and int(d.uo_out.value) == 127
    d.uio_in.value = 1
    await tick(d, 3)
    d.ena.value = 0
    d.rst_n.value = 0
    await Timer(25, "ns")
    assert status(d) == 1
    await tick(d)
    assert status(d) == 0 and int(d.uo_out.value) == 0
