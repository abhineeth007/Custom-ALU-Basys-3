# Custom ALU with Hardware-Level Exception Handling

This project is a Vivado-ready 8-bit ALU for the **Basys 3 FPGA**. It focuses on safe hardware behavior by detecting arithmetic edge cases in combinational logic and preventing invalid data from being committed as a valid processor-style result.

## Features

- **Arithmetic operations:** add, subtract, multiply, divide, modulus
- **Logical operations:** AND, OR, XOR
- **Shift operations:** logical left/right shift
- **Comparison:** signed set-less-than
- **Status flags:** zero, carry-out, negative, overflow
- **Hardware exceptions:** divide-by-zero and arithmetic overflow
- **Basys 3 demo wrapper:** button-based operand loading, LED flag display, seven-segment result display

## File Layout

- `rtl/alu_core.v` - core combinational ALU
- `rtl/debounce_onepulse.v` - debounced button pulse generator
- `rtl/sevenseg_mux.v` - multiplexed seven-segment driver
- `rtl/alu_basys3_top.v` - Basys 3 board top module
- `tb/tb_alu_core.v` - simulation testbench
- `constraints/basys3_alu.xdc` - Basys 3 pin constraints

## ALU Opcode Map

| Opcode | Operation |
| --- | --- |
| `0000` | ADD |
| `0001` | SUB |
| `0010` | AND |
| `0011` | OR |
| `0100` | XOR |
| `0101` | SLL |
| `0110` | SRL |
| `0111` | MUL |
| `1000` | DIV |
| `1001` | MOD |
| `1010` | SLT (signed) |
| `1011` | PASS A |

## Exception Behavior

- **ADD/SUB overflow:** overflow flag is asserted and `exception=1`
- **MUL overflow:** if the full signed product cannot fit in 8 bits, the output is forced to `0x00` and `exception=1`
- **DIV/MOD by zero:** output is forced to `0x00`, `div_by_zero=1`, `exception=1`
- **DIV/MOD signed overflow:** `-128 / -1` and `-128 % -1` are trapped as overflow in 8-bit signed mode

This keeps downstream logic from treating invalid arithmetic results as clean outputs.

When `exception=1`, the design suppresses the `negative` flag so the flag bus clearly distinguishes a valid negative result from a trapped arithmetic event.

## Basys 3 Controls

- `SW[7:0]` - input data bus
- `SW[12:9]` - opcode select
- `BTN_L` - load operand A from `SW[7:0]`
- `BTN_R` - load operand B from `SW[7:0]`
- `BTN_C` - execute selected operation
- `BTN_U` - reset registers

## Output Mapping

- `LED[7:0]` - result
- `LED[8]` - zero
- `LED[9]` - carry-out
- `LED[10]` - negative
- `LED[11]` - overflow
- `LED[12]` - divide-by-zero
- `LED[13]` - exception
- `LED[14]` - load A pulse indicator
- `LED[15]` - load B pulse indicator

Seven-segment display:

- `HEX3` - latched opcode
- `HEX2` - flags nibble `{exception, div_by_zero, overflow, zero}`
- `HEX1 HEX0` - result in hexadecimal

## Running Simulation

From the project root:

```sh
iverilog -g2012 -o custom_alu_basys3/tb/alu_sim \
  custom_alu_basys3/rtl/alu_core.v \
  custom_alu_basys3/tb/tb_alu_core.v
vvp custom_alu_basys3/tb/alu_sim
```

## Importing into Vivado

1. Create a new RTL project for **Basys 3 / xc7a35tcpg236-1**.
2. Add all files from `rtl/`.
3. Set `alu_basys3_top` as the top module.
4. Add `constraints/basys3_alu.xdc`.
5. Add `tb/tb_alu_core.v` as a simulation source.
6. Run simulation, synthesis, implementation, then generate bitstream.

## Project Pitch

This design demonstrates more than basic arithmetic. It shows how a hardware ALU can:

- generate processor-relevant flags for conditional control flow,
- trap invalid arithmetic cases before they corrupt state, and
- stay practical for FPGA deployment with a clean board interface and timing-friendly top-level structure.
