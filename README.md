
# ASCON-AEAD128 Cryptographic Hardware Accelerator Using Verilog HDL

A standalone, iterative RTL implementation of **ASCON-AEAD128**, a lightweight authenticated encryption algorithm standardized by NIST, using Verilog HDL. The project implements encryption, decryption, authentication tag generation, and verification, followed by functional simulation and FPGA-targeted synthesis analysis using Xilinx Vivado.

## Project Overview

The increasing demand for secure communication in embedded systems and resource-constrained devices has made lightweight cryptography an important area of hardware design.

This project focuses on the RTL design and functional verification of an **ASCON-AEAD128 cryptographic hardware accelerator**. The implementation follows an iterative architecture that reuses permutation hardware across multiple clock cycles to perform the cryptographic operations.

The design operates on a 320-bit internal state organized into five 64-bit words and implements the ASCON permutation functions ASCON-p[12] and ASCON-p[8]. An FSM-based controller coordinates initialization, associated data processing, message processing, and finalization.

Both encryption and decryption datapaths are supported, along with authentication tag generation and verification.

The RTL was functionally verified through simulation testbenches and synthesized for an AMD/Xilinx Artix-7 FPGA target using Vivado.

## Key Features

- **ASCON-AEAD128:** Implementation based on the standardized NIST SP 800-232 specification.
- **320-bit Internal State:** Five 64-bit state words (X0, X1, X2, X3, X4).
- **Iterative Architecture:** Reuses permutation logic across multiple clock cycles.
- **ASCON Permutations:** Supports ASCON-p[12] and ASCON-p[8].
- **Encryption:** Converts plaintext into ciphertext and generates an authentication tag.
- **Decryption:** Recovers plaintext and verifies the authentication tag.
- **Authentication:** Supports detection of invalid authentication tags and tampered ciphertext.
- **FSM-Based Control:** Coordinates the different stages of the cryptographic operation.
- **Functional Verification:** Simulation-based testing of encryption and decryption scenarios.
- **FPGA-Targeted Synthesis:** Resource utilization and timing analysis using Xilinx Vivado.

## ASCON-AEAD128 Algorithm

ASCON-AEAD128 is a lightweight authenticated encryption with associated data (AEAD) algorithm. It provides:

- **Confidentiality:** Protects plaintext by converting it into ciphertext.
- **Integrity:** Detects unauthorized modifications to encrypted data.
- **Authentication:** Verifies the authenticity of the received message.

### Main Parameters

| Parameter | Size |
|---|---:|
| Key | 128 bits |
| Nonce | 128 bits |
| Authentication tag | 128 bits |
| Internal state | 320 bits |
| State rate | 128 bits |
| State capacity | 192 bits |
| State words | 5 × 64 bits |

### ASCON State Structure

The internal 320-bit state is divided into five 64-bit words:

- X0 – 64 bits
- X1 – 64 bits
- X2 – 64 bits
- X3 – 64 bits
- X4 – 64 bits

### ASCON Permutation

Each ASCON permutation round consists of three major operations:

1. **Add Round Constant:** A round-dependent constant is injected into the state.
2. **Substitution Layer:** A nonlinear 5-bit S-box is applied across the state.
3. **Linear Diffusion Layer:** Rotations and XOR operations provide diffusion across the five 64-bit words.

The design uses:

- ASCON-p[12] during initialization and finalization.
- ASCON-p[8] during associated data and message processing.

## Hardware Architecture

The accelerator follows an iterative, FSM-controlled architecture.

### Major Functional Blocks

1. **Control Unit (FSM):** Controls the sequence of cryptographic operations.
2. **State Storage:** Maintains the 320-bit internal ASCON state.
3. **Permutation Unit:** Performs the ASCON-p[12] and ASCON-p[8] operations.
4. **Round Constant Logic:** Generates and injects round constants.
5. **Nonlinear Layer:** Implements the ASCON substitution operation.
6. **Linear Diffusion Layer:** Performs the required bit rotations and XOR operations.
7. **Encryption Datapath:** Processes plaintext and produces ciphertext.
8. **Decryption Datapath:** Processes ciphertext and reconstructs plaintext.
9. **Authentication Logic:** Generates and verifies the authentication tag.

### Operational Flow

The high-level cryptographic processing sequence is:

1. **Initialization:** The key and nonce are incorporated into the internal state, followed by the initialization permutation.
2. **Associated Data Processing:** Associated data is absorbed into the state when present.
3. **Message Processing:** Plaintext is processed to generate ciphertext during encryption. During decryption, ciphertext is processed to recover plaintext.
4. **Finalization:** The key is incorporated into the state and the final permutation is performed.
5. **Tag Generation / Verification:** A 128-bit authentication tag is generated during encryption and checked during decryption.

The exact cycle-level operation is controlled by the RTL state machine.

## Verification and Simulation

Functional verification was performed using Verilog testbenches.

The test scenarios cover different associated-data and message-length combinations, including:

- Empty associated data and empty plaintext.
- Partial-block associated data.
- Full-block associated data.
- Empty message processing.
- Partial-block plaintext processing.
- Full-block plaintext processing.
- Encryption and decryption operations.
- Invalid authentication tag and tampered ciphertext scenarios.

### Verification Summary

| Operation | Test Cases | Result |
|---|---:|---|
| Encryption | 6 | Passed |
| Decryption | 8 | Passed |
| **Total** | **14** | **Passed** |

The testbenches check the generated ciphertext, recovered plaintext, authentication tag, and authentication behavior as applicable.

*Note: The test counts represent the current simulation test results. They are not a substitute for exhaustive verification of all possible inputs.*

## Synthesis and Timing Analysis

The RTL design was synthesized using **Xilinx Vivado Design Suite** for the following FPGA target:

**Target Device:** `xc7a35tftg256-1` (Artix-7)

### Resource Utilization

| Resource | Utilization |
|---|---:|
| Look-Up Tables (LUTs) | 1880 |
| Flip-Flops (FFs) | 1181 |

### Timing Analysis

| Parameter | Result |
|---|---:|
| Target Clock Period | 10 ns |
| Target Clock Frequency | 100 MHz |
| Worst Negative Slack (WNS) | +4.969 ns |
| Total Negative Slack (TNS) | 0 ns |

The synthesis and timing reports provide an initial assessment of the design's FPGA-targeted resource utilization and timing characteristics.

**Implementation note:** These results are from Vivado synthesis and timing analysis. The design has not been deployed or tested on a physical FPGA board. Complete I/O timing constraints and package-pin assignments were not established; therefore, these results should not be interpreted as complete physical timing closure.

## Tools and Technologies

| Tool / Technology | Purpose |
|---|---|
| Verilog HDL | RTL design |
| Xilinx Vivado Design Suite | RTL synthesis and analysis |
| Vivado Simulator (XSim) | Functional simulation, if used for the reported test runs |
| Artix-7 FPGA | Synthesis target |
| NIST SP 800-232 | ASCON-AEAD128 specification |

## Repository Structure

The repository can be organized as follows:

```text
ASCON-AEAD128-Verilog/
│
├── rtl/
│   ├── ascon_aead_top.v
│   ├── ascon_permutation.v
│   └── other_rtl_modules.v
│
├── testbench/
│   ├── tb_ascon_aead_top.v
│   └── other_testbenches.v
│
├── simulation/
│   └── simulation_results/
│
├── synthesis/
│   ├── utilization_report/
|   |── drc_report/
│   └── timing_report/
│
├── docs/
│   ├
│   └── project_report.pdf
│
└── README.md
```

*The filenames and folders above are a suggested organization. Update them to match the actual files included in the repository.*

## Limitations

- No physical FPGA board deployment or hardware-level testing has been performed.
- The reported resource utilization and timing are specific to the selected Artix-7 synthesis target and current RTL implementation.
- Complete I/O timing constraints and package-pin assignments are not available.
- Throughput, power consumption, and physical operating frequency have not been experimentally measured.
- Further optimization and extended verification are possible.

## Future Scope

Potential improvements include:

- Pipelining and permutation unrolling for higher throughput.
- Optimization of LUT and flip-flop utilization.
- Power, performance, and area (PPA) optimization.
- Complete timing constraints and implementation analysis.
- FPGA board deployment and hardware-level verification.
- Integration into a RISC-V-based SoC or embedded security subsystem.
- Side-channel analysis and countermeasure development.
- Extended verification using additional test vectors and randomized testing.

## Reference

**NIST SP 800-232 — Ascon-Based Lightweight Cryptography Standards for Constrained Devices: Authenticated Encryption, Hashing, and Extendable Output Functions.**

Official publication: https://csrc.nist.gov/pubs/sp/800/232/final

## Author

Developed as an undergraduate VLSI/RTL design project.

**Project:** ASCON-AEAD128 Cryptographic Hardware Accelerator Using Verilog HDL

**Focus Areas:** RTL Design | Digital Design | Lightweight Cryptography | Functional Verification | FPGA Synthesis
