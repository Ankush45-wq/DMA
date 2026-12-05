# DMA Controller RTL Design & UVM-Based Verification

## 1. Project Overview

This project focuses on the RTL design and UVM-based functional verification of a Direct Memory Access (DMA) Controller using SystemVerilog.

The verification environment is developed using Universal Verification Methodology (UVM) to verify DMA register read and write operations through a reusable, transaction-based testbench.

The project uses QuestaSim for simulation and waveform analysis.

## 2. Tools & Technologies

- **HDL:** SystemVerilog
- **Verification Methodology:** UVM 1.2
- **Simulator:** Siemens QuestaSim 2025.2
- **Waveform Analysis:** EPWave
- **Platform:** EDA Playground

## 3. Project Architecture

The UVM testbench follows a standard layered architecture.

```text
                 DMA TEST
                    |
                 DMA ENV
                    |
                 DMA AGENT
                    |
          +---------+---------+
          |         |         |
       Sequencer  Driver   Monitor
          |         |         |
          +---------+---------+
                    |
                 DMA DUT
                    |
                Scoreboard
```

### UVM Components

| Component | Responsibility |
|---|---|
| Sequence Item | Defines DMA transactions |
| Sequence | Generates READ and WRITE transactions |
| Sequencer | Sends transactions to the driver |
| Driver | Drives transactions to the DUT |
| Monitor | Observes DUT interface activity |
| Agent | Groups driver, monitor and sequencer |
| Scoreboard | Checks actual and expected transactions |
| Environment | Integrates verification components |
| Test | Controls the simulation |

## 4. RTL Design Modules

The DMA RTL design includes:

- `dma_top.sv` – Top-level DMA module
- `dma_reg.sv` – DMA register interface
- `dma_fsm.sv` – Finite State Machine
- `dma_datapath.sv` – Data path logic
- `dma_memory.sv` – Memory module

## 5. Verification Features

The current verification environment covers:

- Register WRITE transaction verification
- Register READ transaction verification
- Address and write-data checking
- Read-data checking
- Reset verification
- Transaction monitoring
- UVM scoreboard-based checking
- Simulation waveform analysis

## 6. Register Verification

The following register transactions were verified:

### WRITE Transactions

| Register Address | Write Data | Result |
|---|---|---|
| 0x08 | 0x10 | PASS |
| 0x0C | 0x40 | PASS |
| 0x10 | 0xD8 | PASS |
| 0x00 | 0x01 | PASS |

### READ Transactions

| Register Address | Expected Data | Result |
|---|---|---|
| 0x08 | 0x10 | PASS |
| 0x0C | 0x40 | PASS |
| 0x10 | 0xD8 | PASS |

## 7. Simulation Results

**Simulator:** QuestaSim 2025.2

**UVM Version:** UVM 1.2

| Verification Metric | Result |
|---|---:|
| WRITE Transactions | 4 |
| READ Transactions | 3 |
| Total Verified Transactions | 7 |
| UVM Errors | 0 |
| UVM Fatal Errors | 0 |
| Compilation Errors | 0 |

**Overall Result: 7/7 register transactions PASS.**

## 8. Waveform Analysis

Waveforms were inspected to verify:

- Clock and reset behaviour
- Register write enable
- Register read enable
- Register addresses
- Register write data
- Register read data
- Internal register values
- Register clearing during reset

### WRITE Verification

![WRITE Verification Waveform](Waveforms/write_verification.png)

### READ Verification

![READ Verification Waveform](Waveforms/read_verification.png)

### Reset Verification

![Reset Verification Waveform](Waveforms/reset_verification.png)

## 9. Project Directory Structure

```text
DMA-Controller-UVM-Verification/
│
├── RTL/
│   ├── dma_top.sv
│   ├── dma_reg.sv
│   ├── dma_fsm.sv
│   ├── dma_datapath.sv
│   └── dma_memory.sv
│
├── UVM/
│   ├── dma_if.sv
│   ├── dma_seq_item.sv
│   ├── dma_sequence.sv
│   ├── dma_sequencer.sv
│   ├── dma_driver.sv
│   ├── dma_monitor.sv
│   ├── dma_agent.sv
│   ├── dma_scoreboard.sv
│   ├── dma_env.sv
│   ├── dma_test.sv
│   └── dma_pkg.sv
│
├── Testbench/
│   └── tb_top.sv
│
├── Waveforms/
│   ├── write_verification.png
│   ├── read_verification.png
│   └── reset_verification.png
│
├── Results/
│   └── simulation_log.txt
│
└── README.md
```

## 10. Future Improvements

- Functional coverage implementation
- SystemVerilog Assertions (SVA)
- Reset assertion and recovery verification
- Randomized transaction testing
- DMA memory-to-memory data transfer verification
- Interrupt and completion verification
- Functional coverage closure

## 11. Learning Outcomes

Through this project, I have worked on:

- SystemVerilog RTL understanding
- UVM testbench architecture
- Transaction-based verification
- Driver and monitor implementation
- Analysis port and scoreboard communication
- Register-level functional verification
- Simulation debugging and waveform analysis

---

**Project Status:** Register-level WRITE, READ and reset verification demonstrated. Full DMA data-transfer verification is planned as a future enhancement.
