
# Asynchronous FIFO Design and Verification

A parameterized **Asynchronous FIFO** designed using Verilog/SystemVerilog, featuring Gray-code pointer synchronization, Clock Domain Crossing (CDC) handling, and a self-checking SystemVerilog verification environment.

The project focuses on RTL design, CDC techniques, FIFO control logic, functional verification, and coverage-driven testing.

---

## 1. Project Overview

An Asynchronous FIFO is used to transfer data between two independent clock domains operating at different frequencies.

This project implements an 8-bit wide, 8-entry asynchronous FIFO using independent read and write clocks. Gray-code pointers and two-stage synchronizers are used to safely communicate pointer information across clock domains.

### Key Features

- Parameterized FIFO architecture.
- Independent read and write clock domains.
- Gray-code read and write pointers.
- Clock Domain Crossing (CDC) synchronization.
- Two-stage synchronizer architecture.
- Full and Empty flag generation.
- Overflow and Underflow protection.
- Dual-clock memory architecture.
- Layered SystemVerilog testbench.
- Self-checking scoreboard.
- Functional coverage using SystemVerilog covergroups.
- Directed and constrained-random verification.

---

## 2. Design Specifications

| Parameter | Specification |
|---|---|
| Data Width | 8 bits |
| FIFO Depth | 8 entries |
| Write Clock Period | 10 ns |
| Read Clock Period | 14 ns |
| Pointer Width | 4 bits |
| Memory Address Width | 3 bits |
| Reset | Active-high asynchronous |
| RTL Language | SystemVerilog |
| Verification Language | SystemVerilog |
| Simulation Tool | Xilinx Vivado 2025.2 / XSim |

---

## 3. RTL Design Architecture

### Block Diagram

```mermaid
flowchart TB
    subgraph W["Write Clock Domain"]
        WC["Write Control"]
        WP["Binary Write Pointer"]
        WG["Gray Write Pointer"]
    end

    subgraph R["Read Clock Domain"]
        RC["Read Control"]
        RP["Binary Read Pointer"]
        RG["Gray Read Pointer"]
    end

    S1["2-Stage Synchronizer"]
    S2["2-Stage Synchronizer"]
    MEM[("Dual-Clock FIFO Memory")]

    WC --> WP --> WG
    WG --> S1 --> RC
    RC --> RP --> RG
    RG --> S2 --> WC
    WP -->|"Write Address"| MEM
    RP -->|"Read Address"| MEM
```

### Main RTL Modules

**1. Write Control Logic**

- Maintains the binary write pointer.
- Generates the Gray-code write pointer.
- Generates the memory write address.
- Implements FIFO full detection.
- Prevents write pointer advancement when the FIFO is full.

**2. Read Control Logic**

- Maintains the binary read pointer.
- Generates the Gray-code read pointer.
- Generates the memory read address.
- Implements FIFO empty detection.
- Prevents read pointer advancement when the FIFO is empty.

**3. Synchronizer**

- Implements a two-stage flip-flop synchronizer.
- Synchronizes the Gray-coded write pointer into the read clock domain.
- Synchronizes the Gray-coded read pointer into the write clock domain.
- Reduces metastability propagation during Clock Domain Crossing.

**4. Dual-Clock Memory**

- Stores 8-bit data entries.
- Supports independent read and write clocks.
- Performs writes only when the FIFO is not full.
- Performs reads only when the FIFO is not empty.

### Gray-Code Pointer Logic

Binary pointers are converted into Gray code before crossing clock domains.

The conversion is performed using:

\[
Gray = Binary xor (Binary >> 1)
\]

Only one bit changes between consecutive Gray-code values, reducing the risk of inconsistent multi-bit pointer sampling during CDC.

### Full and Empty Detection

- **Full:** Detected by comparing the next write Gray pointer with the synchronized read Gray pointer, with the two most significant bits inverted.
- **Empty:** Detected when the next read Gray pointer matches the synchronized write Gray pointer.

---

## 4. RTL File Structure

```text
RTL/
├── Top_fifo.sv
├── Synchonizer.sv
├── Write_Domain.sv
├── read_domain.sv
└── memory.v
```

| File | Module | Description |
|---|---|---|
| Memory.sv | memory | Dual-clock FIFO memory |
| Synchonizer.sv | synchronizer | Two-stage CDC synchronizer |
| Write_Domain.sv | write_control | Write pointer and full logic |
| read_domain.sv | read_control | Read pointer and empty logic |
| Top_fifo.v | Top_fifo | Top-level integration |

---

## 5. SystemVerilog Verification Architecture

A layered, class-based SystemVerilog testbench was developed to verify FIFO functionality.

### Testbench Architecture

```mermaid
flowchart TB
    GEN["Generator"]
    TRANS["Transaction Class"]
    MB1["Generator-to-Driver Mailbox"]
    DRV["Driver"]
    DUT["Asynchronous FIFO DUT"]
    MON["Monitor"]
    MB2["Monitor-to-Scoreboard Mailbox"]
    SCB["Scoreboard"]
    COV["Functional Coverage"]

    GEN --> TRANS --> MB1 --> DRV
    DRV --> DUT
    DUT --> MON
    MON --> MB2 --> SCB
    DRV --> COV
    MON --> COV
```

### Testbench Components

**1. Transaction**

Defines randomized read enable, write enable, and input data.

**2. Generator**

- Generates directed test transactions.
- Generates constrained-random read/write operations.
- Sends transactions to the driver using a mailbox.

**3. Driver**

- Drives FIFO inputs through a virtual interface.
- Coordinates read and write operations with their respective clocks.
- Applies generated transactions to the DUT.

**4. Monitor**

- Observes read and write clock domains independently.
- Captures accepted FIFO operations.
- Samples full and empty conditions for functional coverage.
- Sends observed transactions to the scoreboard.

**5. Scoreboard**

- Maintains a reference queue.
- Checks FIFO data ordering.
- Compares expected and actual read data.
- Tracks passed and failed checks.

**6. Functional Coverage**

Three covergroups are implemented:

| Covergroup | Coverage Points |
|---|---|
| Operation Coverage | Idle, Write Only, Read Only, Simultaneous Read/Write |
| Write/Full Coverage | Write Enable × Full Flag |
| Read/Empty Coverage | Read Enable × Empty Flag |

Functional coverage helps identify which operation combinations and boundary conditions have been exercised.

---

## 6. Verification Scenarios

The following directed and randomized scenarios are included:

| No. | Test Scenario | Purpose |
|---|---|---|
| 1 | Idle Operation | Verify no-operation condition |
| 2 | FIFO Fill | Verify sequential write operations |
| 3 | Write While Full | Test overflow protection |
| 4 | Simultaneous Read/Write While Full | Verify boundary behavior |
| 5 | FIFO Drain | Verify sequential read operations |
| 6 | Read While Empty | Test underflow protection |
| 7 | Simultaneous Read/Write While Empty | Verify empty-boundary behavior |
| 8 | Read After Empty FIFO Write | Verify data availability after writing |
| 9 | Randomized Transactions | Exercise different read/write combinations |

---

## 7. Verification Results

### Simulation Summary

| Metric | Result |
|---|---:|
| Total Checks | 75 |
| Passed Checks | 75 |
| Failed Checks | 0 |
| Simulation Status | PASS |

### Functional Coverage

| Coverage Group | Coverage |
|---|---:|
| Operation Coverage | 100% |
| Write/Full Coverage | 100% |
| Read/Empty Coverage | 100% |

### Verification Highlights

- Verified FIFO data ordering using a reference queue.
- Checked full and empty boundary scenarios.
- Achieved 100 % Functional Coverage.
- Exercised simultaneous read and write operations.
- Achieved 75 passing checks with zero reported failures.

---

## 8. Tools and Technologies

- **HDL:** SystemVerilog
- **Simulation:** Xilinx Vivado 2025.2 / XSim
- **Verification:** Class-based SystemVerilog Testbench
- **Coverage:** SystemVerilog Functional Coverage

---

## 9. Key Concepts Demonstrated

`RTL Design` · `Asynchronous FIFO` · `Clock Domain Crossing (CDC)` · `Gray Code` · `Metastability` · `Two-Stage Synchronizer` · `SystemVerilog` · `Functional Coverage` · `Class Based SV Testbench` · `Self-Checking Testbench` · `Scoreboard` · `Constrained Random Verification` · `FIFO Overflow and Underflow Protection`

---

## 11. References and Acknowledgements

The following resources were referred to during the development, implementation, verification, and documentation of this project.

1. **SystemVerilog for Verification: A Guide to Learning the Testbench Language Features**
   - Authors: Chris Spear and Greg Tumbush
   - Publisher: Springer
   - Edition: Third Edition, 2012
   - Relevant topics: SystemVerilog classes, randomization, mailboxes, testbench architecture, and functional coverage.
   - [Springer – Book Reference](https://link.springer.com/book/10.1007/978-1-4614-0715-7)

2. **AI-Assisted Learning and Documentation**
   - OpenAI ChatGPT was used as an auxiliary tool for conceptual clarification, debugging assistance, and structuring and refining the project documentation, including the README.
   - The RTL design code, testbench implementation code, simulation, and verification results were developed and evaluated by the project author Om Patel.

---

*This project was developed for academic learning and practical exploration of RTL design and SystemVerilog-based functional verification.*

---

## Conclusion

This project demonstrates the design and verification of an asynchronous FIFO using Gray-code pointer synchronization and a class-based SystemVerilog testbench.

It provides practical experience with RTL design, Clock Domain Crossing, functional coverage, constrained-random testing, and self-checking verification methodologies.
