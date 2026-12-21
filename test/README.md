# Verify the dual-mode CORDIC

Use Python 3, Icarus Verilog and GNU Make. Run these commands from this test directory.

```sh
python -m pip install -r requirements.txt
make -B
python -m cocotb_tools.check_results results.xml
python exhaustive.py
```

The first simulation checks 512 rotation codes, 81 vector pairs and the control interface. The separate exhaustive script compiles the RTL and checks all 65,536 signed vector pairs against Python. The default GitHub test workflow runs the cocotb suite only.

## Inspect results

Open the supplied RTL trace from this directory with `gtkwave ../evidence/local.fst tb.gtkw`. For a fresh run use `gtkwave tb.fst tb.gtkw`. Look for a one-clock done pulse on uio_out[5] and a sustained valid bit on uio_out[6]. The data bus changes with uio_in[3].

## Gate-level run

The GDS workflow includes a gate-level test. For a local run set PDK_ROOT to the installed SKY130 PDK parent and copy the hardened powered netlist to gate_level_netlist.v in this directory. Run `make -B GATES=yes`. The exhaustive script targets RTL only.
