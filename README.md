# UART-Controlled 8-bit ALU with FSM Controller

A Verilog RTL project integrating a UART receiver, command FSM, 8-bit combinational ALU and UART transmitter. The integrated design was verified by simulation and synthesized in AMD Vivado.

## Architecture

```text
Serial RX --> UART RX --> Command FSM --> ALU --> UART TX --> Serial TX
              byte/valid   A, B, opcode    result
```

The receiver asserts `data_valid` for one clock per received byte. The command FSM captures the opcode, operand A and operand B in sequence and asserts `cmd_valid` after the third byte. The top-level module starts transmission of the ALU result when the transmitter is idle.

## UART protocol

- Default system clock: 100 MHz
- Baud rate: 9600
- Frame format: 8N1 (8 data bits, no parity, 1 stop bit), LSB first
- Request: three raw bytes, in the order opcode, A, B
- Response: one result byte (the zero flag is not transmitted)
- Wait for the response to finish before sending another command.

Example (hex): `00 07 05` → `0C` (7 + 5 = 12).

## Operations and verified test vectors

All values in the table are hexadecimal. Arithmetic results are 8-bit.

| Opcode | Operation | A | B | Expected response |
| --- | --- | --- | --- | --- |
| 00 | ADD | 07 | 05 | 0C |
| 01 | SUB | 07 | 05 | 02 |
| 02 | AND | 09 | 04 | 00 |
| 03 | OR | 09 | 04 | 0D |
| 04 | XOR | 09 | 04 | 0D |
| 05 | NOT A | 09 | 00 | F6 |

NOT ignores B, but the third byte must still be sent.

## RTL modules

| Module | Function |
| --- | --- |
| `ALU` | Performs six operations and computes the zero flag |
| `FSM` | Captures the three command bytes |
| `ALU_FSM_TOP` | Integrates the command FSM and ALU |
| `UART_RX` | Receives and decodes serial bytes |
| `UART_TX` | Serializes the result byte |
| `UART_ALU_TOP` | Integrates the entire UART-controlled ALU |

## Run simulation in Vivado

1. Add the RTL files to Design Sources and testbench files to Simulation Sources.
2. Set `UART_ALU_TOP_TB` as the simulation top.
3. Run Behavioral Simulation and select **Run All**. The default 1 µs simulation is too short for 9600-baud UART frames.
4. Check the Tcl Console for the six operation results and final PASS message.

The self-checking end-to-end testbench sends serial command frames and independently decodes the transmitted reply. It checks the returned data, frame validity and timeout rather than only inspecting internal ALU signals.

## Verification status

- All six serial round-trip operation tests passed in Vivado behavioral simulation.
- The full integrated `UART_ALU_TOP` synthesized successfully.
- These tests cover one vector per operation; they are not exhaustive.
- Physical FPGA board validation has not been performed.

## Files
### Design Sources
- `ALU.v` – 8-bit arithmetic and logic unit
- `FSM.v` – FSM based controlled logic
- `ALU_FSM_TOP.v` – ALU and FSM integration
- `UART_RX.v` – UART receiver
- `UART_TX.v` – UART transmitter
- `UART_ALU_TOP.v` – Complete integrated design

### Simulation Sources
- `ALU_TB` – ALU testbench
- `FSM_TB` – FSM testbench
- `ALU_FSM_TOP_TB` – ALU and FSM integration testbench
- `UART_RX_TB` – UART receiver testbench
- `UART_TX_TB` – UART transmitter testbench
- `UART_ALU_TOP_TB` – End-to-end UART verification for all six ALU operations

## Simulation and Synthesis Results

### Integrated RTL Schematic
![UART ALU Integrated Schematic](./UART_ALU_INTEGRATED_SCHEMATIC.png)

### End-to-End UART Test
![End-to-End UART Test](./UART_ALU_end_to_end_pass.png)

### All Six Operations Passed
![All Six Operations Passed](./UART_ALU_all_operations_pass.png)
