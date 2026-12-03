# Advent of Code 2026 in SystemVerilog

[Advent of Code 2026](https://adventofcode.com/2026) solutions written in SystemVerilog and run with Verilator.

## Useful commands

Commands should be run from each day's individual folder.

Compiling the SystemVerilog code.
`verilator --binary -j 0 --top-module solution solution.sv`

Testing the example from the problem.
`./obj_dir/Vsolution +input=sample.txt`

Running the solution on the personalised input.
`./obj_dir/Vsolution +input=input.txt`
