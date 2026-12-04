# Lab Full Pipeline

## Design Scope and Assumptions

- **In scope:** A five-stage pipelined MIPS processor with instruction fetch (`IF`), instruction decode (`ID`), execute (`EX`), memory access (`MEM`), and writeback (`WB`) stages.
- **Supported instructions:** R-type `add`, `sub`, `and`, `or`, and `slt`; `lw`; `sw`; and `beq`.
- **Optimization:** Data forwarding from the `EX/MEM` and `MEM/WB` pipeline registers, plus load-use hazard detection and one-cycle stalling.
- **Out of scope:** Cache hierarchy, floating-point instructions, `mult`/`div`, speculative execution, branch prediction, and hardware synthesis constraints.
- **Assumptions:** The design uses positive-edge-triggered pipeline registers, an active-high reset, separate behavioral instruction and data memories, and word-indexed 32-bit addresses. The PC increments by one instruction because the instruction memory is indexed by instruction number rather than byte address.
- **Limitations:** The memory arrays are initialized with `$readmemb` for behavioral simulation. The current design redirects the PC for taken branches but does not flush instructions that were already fetched before the branch was resolved.

## Requirements

| Requirement | Description | Verification Method |
|---|---|---|
| REQ-01 | The processor shall fetch, decode, execute, access memory, and write back supported 32-bit MIPS instructions through five sequential pipeline stages. | Behavioral simulation and PC/pipeline-register waveform inspection |
| REQ-02 | The forwarding unit shall resolve supported RAW hazards by forwarding results from the `EX/MEM` and `MEM/WB` registers to the Execute-stage ALU inputs. | Dependent R-type instruction sequences and `forward_a`/`forward_b` waveform signals |
| REQ-03 | The hazard detection unit shall detect a load-use dependency and insert one bubble while holding the PC and IF/ID register. | `lw` followed immediately by a dependent ALU instruction and `stall` waveform inspection |
| REQ-04 | The processor shall read instruction and data memory contents from the repository memory files. | Simulation using `instr_opt2.mem` and `data_opt.mem` |
| REQ-05 | The branch logic shall select the branch target when a `beq` comparison is true. | Branch instruction test and PC waveform trace |

## Architecture

The processor is divided into five pipeline stages separated by the `IF/ID`, `ID/EX`, `EX/MEM`, and `MEM/WB` pipeline registers. The Decode stage generates the control signals, which travel with the instruction to the stage where they are used.

The forwarding unit is located logically in the Execute stage. It compares the source registers in `ID/EX` with the destination registers in `EX/MEM` and `MEM/WB`. An `EX/MEM` result has priority because it is newer. Loads are not forwarded from `EX/MEM`; a load-use dependency is handled by the hazard detection unit instead.

The hazard detection unit is located logically between Fetch and Decode. It compares the instruction in `IF/ID` with the load instruction in `ID/EX`. When a dependency is detected, it holds the PC and IF/ID register and clears the ID/EX control signals to insert a one-cycle bubble.

### Timing or Behavioral Summary

The pipeline normally accepts one instruction per cycle after filling. A dependent ALU instruction can use forwarding without a stall. A load followed immediately by an instruction that uses the loaded register requires one stall cycle because the loaded value is not available early enough for the next Execute stage.

Waveform screenshots are stored in the repository's `Waveforms/` directory:

![MIPS optimized pipeline waveform, part 1](Waveforms/MIPS_Opt_P1.png)

![MIPS optimized pipeline waveform, part 2](Waveforms/MIPS_Opt_P2.png)

![MIPS optimized pipeline waveform, part 3](Waveforms/MIPS_Opt_P3.png)

## Implementation

### Source Code

#### Top-Level and Testbench

| File | Description |
|---|---|
| [`mips_pipeline.v`](mips_pipeline.v) | Structural top module connecting Fetch, Decode, Execute, Memory, forwarding, and hazard detection. |
| [`Testbenches/mips_pipeline_tb.v`](Testbenches/mips_pipeline_tb.v) | Clock and reset testbench that runs the complete pipeline simulation. |

#### Fetch Stage

| File | Description |
|---|---|
| [`Fetch/fetch.v`](Fetch/fetch.v) | Connects the PC, instruction memory, PC incrementer, branch-selection mux, and IF/ID latch. |
| [`Fetch/pc_fetch.v`](Fetch/pc_fetch.v) | Stores and updates the program counter. |
| [`Fetch/instr_mem_fetch.v`](Fetch/instr_mem_fetch.v) | Loads `instr_opt2.mem` and supplies instructions based on the PC index. |
| [`Fetch/adder_fetch.v`](Fetch/adder_fetch.v) | Computes the next sequential PC. |
| [`Fetch/mux_fetch.v`](Fetch/mux_fetch.v) | Selects the sequential PC or branch target. |
| [`Fetch/if_id.v`](Fetch/if_id.v) | Pipeline register between Fetch and Decode; it can be held during a stall. |

#### Decode Stage

| File | Description |
|---|---|
| [`Decode/decoder.v`](Decode/decoder.v) | Connects control generation, register-file reads, sign extension, and the ID/EX latch. |
| [`Decode/control_decoder.v`](Decode/control_decoder.v) | Generates WB, memory, and Execute control signals. All-zero instructions are treated as NOPs. |
| [`Decode/regfile_decoder.v`](Decode/regfile_decoder.v) | Stores 32-bit registers, performs register reads and writeback, and protects register `$zero`. |
| [`Decode/signext_decoder.v`](Decode/signext_decoder.v) | Sign-extends 16-bit immediate values. |
| [`Decode/id_ex.v`](Decode/id_ex.v) | Pipeline register between Decode and Execute; it inserts a bubble when `stall` is asserted. |
| [`Decode/hazard_detection.v`](Decode/hazard_detection.v) | Detects load-use hazards and generates the stall signal. |

#### Execute Stage

| File | Description |
|---|---|
| [`Execute/execute.v`](Execute/execute.v) | Connects the Execute-stage datapath and EX/MEM latch. |
| [`Execute/forward_unit_execute.v`](Execute/forward_unit_execute.v) | Selects EX/MEM or MEM/WB forwarding for the two ALU operands. |
| [`Execute/alu_execute.v`](Execute/alu_execute.v) | Performs arithmetic, logical, and set-less-than operations. |
| [`Execute/alu_control_execute.v`](Execute/alu_control_execute.v) | Converts ALU operation fields and function codes into ALU controls. |
| [`Execute/adder_execute.v`](Execute/adder_execute.v) | Calculates the branch target address. |
| [`Execute/top_mux_execute.v`](Execute/top_mux_execute.v) | Selects the second ALU operand between register data and the sign-extended immediate. |
| [`Execute/ex_mem.v`](Execute/ex_mem.v) | Pipeline register between Execute and Memory. |

#### Memory and Writeback Stages

| File | Description |
|---|---|
| [`Memory/memory.v`](Memory/memory.v) | Connects data memory, branch decision logic, writeback selection, and the MEM/WB latch. |
| [`Memory/data_memory.v`](Memory/data_memory.v) | Loads `data_opt.mem` and performs behavioral reads and writes. |
| [`Memory/and_memory.v`](Memory/and_memory.v) | Generates `PCSrc` from the branch control signal and ALU zero result. |
| [`Writeback/mux_writeback.v`](Writeback/mux_writeback.v) | Implements the writeback data selection. The module is named `mux_memory` in the source. |

#### Memory Initialization Files

| File | Description |
|---|---|
| [`instr_opt2.mem`](instr_opt2.mem) | Instruction program used to exercise loads, stores, ALU dependencies, forwarding, stalls, and branches. |
| [`data_opt.mem`](data_opt.mem) | Initial data-memory contents used by the load and store instructions. |

### Implementation Notes

- The forwarding unit gives priority to the `EX/MEM` result over the `MEM/WB` result so the newest available value is used.
- The hazard detector only stalls for load-use hazards. ALU-to-ALU dependencies are handled by forwarding.
- A stall holds the PC and IF/ID register while the ID/EX register receives zeroed control and data values, creating a bubble.
- The instruction memory is initialized to zero beyond the loaded program, and all-zero instructions are decoded as NOPs for cleaner simulation behavior.
- The design uses behavioral memories and is intended for simulation rather than a specific FPGA memory implementation.

## Verification

### Verification Strategy

The design is verified using **behavioral simulation in Vivado's simulator**.

Verification covers:

- Normal instruction fetch, decode, Execute, Memory, and Writeback operation.
- R-type arithmetic and logical operations.
- ALU dependencies requiring EX/MEM and MEM/WB forwarding.
- Load-use dependencies requiring a one-cycle stall.
- Reset and initialization behavior.
- Load and store memory operations.
- Taken and not-taken branch control signals and PC redirection.

### Testbench and Waveform

The complete-pipeline testbench is available [`here`](Testbenches/mips_pipeline_tb.v). It generates a clock, asserts reset for the initial portion of the simulation, and then allows the pipeline to execute the instruction memory program.

The waveform screenshots are available here:

- [`MIPS_Opt_P1.png`](Waveforms/MIPS_Opt_P1.png)
- [`MIPS_Opt_P2.png`](Waveforms/MIPS_Opt_P2.png)
- [`MIPS_Opt_P3.png`](Waveforms/MIPS_Opt_P3.png)

Important signals to observe include `stall_mips`, `forward_a_mips`, `forward_b_mips`, `forwarded_rdata1_mips`, `forwarded_rdata2_mips`, the PC, the IF/ID and ID/EX registers, ALU results, and writeback data.

### Results

| Test Case | Expected Result | Observed Result | Status |
|---|---|---|---|
| TC-01 — Reset and instruction flow | Reset clears the PC and pipeline registers; instructions then advance through the five stages. | PC and pipeline registers begin advancing after reset. | Pass |
| TC-02 — ALU forwarding | Dependent R-type instructions receive the newest ALU result without a stall. | `forward_a_mips` and `forward_b_mips` select EX/MEM or MEM/WB data during dependencies. | Pass |
| TC-03 — Load-use hazard | A dependent instruction immediately following `lw` causes one stall and then executes with the correct value. | A one-cycle `stall_mips` pulse appears for the load-use dependencies. | Pass |
| TC-04 — Memory operations | `lw` reads initialized data and `sw` writes the calculated value to data memory. | Load and store control signals and memory-stage values appear in the waveform. | Pass |
| TC-05 — Branch control | A taken `beq` selects the branch target, while a false comparison continues sequential execution. | The PC selects the branch target when `PCSrc` is asserted. | Partial; pipeline flushing is not implemented |

## Reproduction Instructions

### Tools and Versions

- **Simulator / synthesis tool:** Xilinx Vivado Simulator; the exact Vivado version may vary by installation.
- **Language / standard:** Verilog HDL.
- **Operating system:** Windows, Linux, or macOS supported by the Vivado installation.
- **Additional dependencies:** None beyond Vivado and the files in this directory.

### Build and Run

In Vivado:

1. Add all Verilog files in `Decode/`, `Execute/`, `Fetch/`, `Memory/`, `Writeback/`, and the top-level `mips_pipeline.v` to the project.
2. Add `Testbenches/mips_pipeline_tb.v` as the simulation source and select `mips_pipeline_tb` as the simulation top.
3. Add `instr_opt2.mem` and `data_opt.mem` to the project or copy them into the simulator's working directory so `$readmemb` can locate them.
4. Run Behavioral Simulation.
5. Add the internal pipeline signals to the waveform and run for at least 300 ns.

## Repository Organization

```text
.
├── README_MIPS_Opt.md
├── mips_pipeline.v
├── instr_opt2.mem
├── data_opt.mem
├── Decode/
│   ├── control_decoder.v
│   ├── decoder.v
│   ├── hazard_detection.v
│   ├── id_ex.v
│   ├── regfile_decoder.v
│   └── signext_decoder.v
├── Execute/
│   ├── adder_execute.v
│   ├── alu_control_execute.v
│   ├── alu_execute.v
│   ├── ex_mem.v
│   ├── execute.v
│   ├── forward_unit_execute.v
│   └── top_mux_execute.v
├── Fetch/
│   ├── adder_fetch.v
│   ├── fetch.v
│   ├── if_id.v
│   ├── instr_mem_fetch.v
│   ├── mux_fetch.v
│   └── pc_fetch.v
├── Memory/
│   ├── and_memory.v
│   ├── data_memory.v
│   └── memory.v
├── Writeback/
│   └── mux_writeback.v
├── Testbenches/
│   └── mips_pipeline_tb.v
└── Waveforms/
    ├── MIPS_Opt_P1.png
    ├── MIPS_Opt_P2.png
    └── MIPS_Opt_P3.png
```

## Known Issues and Future Improvements

- Taken branches redirect the PC, but the current pipeline does not flush instructions already present in the IF/ID and ID/EX stages. This can allow instructions after a taken branch to execute before the redirected instruction reaches the pipeline.
- Branch comparison forwarding and branch flushing should be verified with a test program that makes the wrong-path instructions produce visible register or memory changes.
- Future work could add branch flushing, branch prediction, additional instruction types, byte-addressed memory, and separate instruction/data cache support.
