# Assignment 3: Dual-Port RAM and Memory Verification

32-bit x 256-location dual-port RAM (Port A = write, Port B = read) with a self-checking testbench.

## Files
- `rtl/dp_ram.v`          : RAM design
- `tb/tb_dp_ram.v`        : testbench (3.1 basic test + read latency, 3.2 automatic memory test)
- `sim/simulation_log.txt`: console output of the run (PASS, 0 errors)
- `waveform/`             : waveform screenshot showing the read latency

## Run (Icarus Verilog)
    iverilog -g2012 -o sim.out rtl/dp_ram.v tb/tb_dp_ram.v
    vvp sim.out
    gtkwave tb_dp_ram.vcd

## Observation
Read latency is 1 clock cycle: the read address is captured on the rising clock edge
and rd_data (a register) updates right after that edge.
