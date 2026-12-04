# Lab Full Pipeline

<!--
Replace every item in square brackets before submitting.
Keep this README focused on what the design does, how it is used, and how it was verified.
-->

## Design Scope and Assumptions

- **In scope:** 5-Stage pipelined MIPS processor (`IF`, `ID`, `EX`, `MEM`, `WB`) supporting R-Type arithmetic/logical instructions (`add`, `sub`, `and`, `or`, `slt`), memory instructions (`lw`, `sw`), and control flow (`beq`)
- **Out of scope:** Cache hierarchy, floating-point operations, multi-cycle multiply/divide units (`mult`/`div`), and hardware synthesis constraints.
- **Assumptions:** Synchronous positive-edge-triggered clocking across all pipeline registers, synchronous active-high reset initializing the PC to `0x00000000`, separate single-cycle instruction and data memories, and 32-bit word-aligned addressing.
- **Limitations:** Memory arrays are preloaded via `instr.mem` and `data.mem` or hardcoded initialization for behavioral simulation only.

## Requirements

| Requirement | Description | Verification Method |
|---|---|---|
| REQ-01 | The processor shall fetch, decode, execute, access memory, and write back 32-bit MIPS instructions across five sequential pipeline stages (`IF`, `ID`, `EX`, `MEM`, `WB`). | Behavioral simulation |
| REQ-02 | The forwarding unit shall resolve RAW data hazards by forwarding results from the `EX/MEM` and `MEM/WB` pipeline registers to the ALU inputs without stalling. | Testbench execution of dependent ALU sequences |
| REQ-03 | The control unit and branch logic shall flush incorrect sequential instructions from the pipeline when a `beq` branch condition evaluates as taken. | Testbench branch test cases and PC trace check |

## Architecture

The processor divides instruction execution into five stages separated by four inter-stage pipeline registers (`IF/ID`, `ID/EX`, `EX/MEM`, `MEM/WB`). Control signals are generated in the `ID` stage and propagate alongside the instruction data through each pipeline register until needed.

### Timing or Behavioral Summary

Save diagrams in the repository's `images/` folder. Use relative paths so they display on GitHub.

![Timing Diagram](images/[timing-diagram-filename].png)

## Implementation

### Source Code

| File | Description |
|---|---|
| [`[module].v`](LINK_TO_IMPLEMENTATION_CODE) | [Primary implementation module] |
| [`[component].v`](LINK_TO_COMPONENT_CODE) | [Supporting component] |
| [`[testbench].v`](LINK_TO_TESTBENCH_CODE) | [Verification testbench] |

### Implementation Notes

- [Explain one important design decision.]
- [Identify any parameterization, reusable module, or interface convention.]
- [Document any deliberate simplification made for this lab.]

## Verification

### Verification Strategy

The design is verified using **[simulation, formal checks, hardware testing, or another method]**.

Verification covers:

- [Normal operating case]
- [Boundary or maximum-value case]
- [Reset or initialization case]
- [Invalid, stalled, or exceptional case, if applicable]

### Testbench and Waveform

Save screenshots and waveform images in the repository's `images/` folder.

![Testbench or waveform](images/[testbench-screenshot-filename].png)

The testbench source is available [*here*](LINK_TO_TESTBENCH_CODE).

### Results

| Test Case | Expected Result | Observed Result | Status |
|---|---|---|---|
| TC-01 — [Name] | [Expected behavior] | [Observed behavior] | Pass / Fail |
| TC-02 — [Name] | [Expected behavior] | [Observed behavior] | Pass / Fail |
| TC-03 — [Name] | [Expected behavior] | [Observed behavior] | Pass / Fail |

## Reproduction Instructions

### Tools and Versions

- **Simulator / synthesis tool:** [Name and version]
- **Language / standard:** [Verilog/SystemVerilog version]
- **Operating system:** [macOS, Windows, Linux, or other]
- **Additional dependencies:** [List any required tools or libraries]

### Build and Run

```bash
# Replace these commands with the commands required for this lab.
[compile-command]
[run-command]
```

Expected output:

```text
[Paste a short representative output or result here.]
```

## Repository Organization

```text
.
├── README.md
├── images/
│   ├── [timing-diagram-filename].png
│   └── [testbench-screenshot-filename].png
├── [source-files]
└── [testbench-files]
```

## Known Issues and Future Improvements

- [Document any known issue, unverified behavior, or technical debt.]
- [Describe a realistic improvement or extension.]
