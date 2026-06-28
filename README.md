# 🚀 5-Stage Pipelined RISC-V Processor (RV32I) in Verilog

A complete implementation of a **32-bit RV32I 5-stage pipelined RISC-V processor** designed in **Verilog HDL**, featuring hazard detection, forwarding, branch handling, and memory support.

This project demonstrates the implementation of a classic RISC pipeline architecture similar to modern processor designs and serves as an educational as well as practical reference for computer architecture and digital design enthusiasts.

---

## 📌 Features

- ✅ RV32I Instruction Set Support
- ✅ 5-Stage Pipeline Architecture
- ✅ Data Hazard Detection Unit
- ✅ Forwarding Unit
- ✅ Pipeline Stall Logic
- ✅ Pipeline Flush Logic
- ✅ Branch and Jump Instructions
- ✅ Load/Store Operations
- ✅ Register File with Internal Bypass
- ✅ Separate Instruction and Data Memory
- ✅ Complete Testbench for Verification

---

## 🏗️ Pipeline Architecture

The processor implements the standard 5-stage RISC pipeline:

```text
┌────────┐
│ IF     │ Instruction Fetch
└────┬───┘
     ↓
┌────────┐
│ ID     │ Instruction Decode / Register Fetch
└────┬───┘
     ↓
┌────────┐
│ EX     │ Execute / ALU Operations
└────┬───┘
     ↓
┌────────┐
│ MEM    │ Memory Access
└────┬───┘
     ↓
┌────────┐
│ WB     │ Write Back
└────────┘
```

---

## 📂 Project Structure

| File | Description |
|------|-------------|
| `riscv_core.v` | Main processor implementation |
| `control_unit.v` | Instruction decode and control logic |
| `alu.v` | Arithmetic Logic Unit |
| `imm_gen.v` | Immediate value generator |
| `reg_file.v` | Register file implementation |
| `imem.v` | Instruction memory |
| `dmem.v` | Data memory |
| `hazard_unit.v` | Hazard detection and forwarding |
| `pipeline_regs.v` | Pipeline register implementations |
| `riscv_defs.v` | Global definitions and constants |
| `riscv_tb.v` | Testbench |
| `program.hex` | Instruction memory initialization |
| `verify_ports.py` | Port verification utility |

---

## ⚙️ Supported RV32I Instructions

### R-Type
- ADD
- SUB
- AND
- OR
- XOR
- SLL
- SRL
- SRA
- SLT
- SLTU

### I-Type
- ADDI
- Logical Immediate Operations

### Load/Store
- LW
- SW

### Branch Instructions
- BEQ
- BNE
- BLT
- BGE
- BLTU
- BGEU

### Jump Instructions
- JAL
- JALR

### Upper Immediate Instructions
- LUI
- AUIPC

---

## 🔄 Hazard Handling

### Data Hazards
The processor handles data hazards using:

- EX/MEM Forwarding
- MEM/WB Forwarding
- Load-Use Hazard Detection
- Pipeline Stalling

### Control Hazards
Control hazards are handled using:

- Pipeline Flushing
- Branch Resolution Logic
- Jump Control Logic

---

## 🧠 Forwarding Logic

```text
EX/MEM ----\
            ---> Forwarding Unit ---> ALU Input
MEM/WB ----/
```

The forwarding unit eliminates unnecessary stalls by directly forwarding data from later pipeline stages.

---

## 📊 Memory Organization

### Instruction Memory
- Size: 4 KB
- Word-addressable
- Initialized using `program.hex`

### Data Memory
- Size: 4 KB
- Supports read and write operations

---

## 🔧 Simulation

### Using Icarus Verilog

Compile:

```bash
iverilog -o riscv_sim *.v
```

Run:

```bash
vvp riscv_sim
```

Generate waveform:

```bash
gtkwave dump.vcd
```

---

## 🧪 Testing

The testbench (`riscv_tb.v`) verifies:

- Instruction execution
- Register updates
- Memory operations
- Hazard handling
- Pipeline stalls
- Pipeline flushes

Debug outputs include:

- Current PC
- Current instruction
- Stall signals
- Flush signals
- Register values
- Memory contents

---

## 🛠️ Technologies Used

- Verilog HDL
- RV32I ISA
- Icarus Verilog
- GTKWave
- Python (Verification Utilities)

---

## 📚 Concepts Implemented

- Computer Architecture
- Pipelined Processor Design
- Hazard Detection
- Forwarding Units
- Pipeline Registers
- Control Logic
- Memory Systems
- Branch Handling
- Register Bypassing

---

## 🚀 Future Improvements

- Branch Prediction Unit
- Cache Memory
- CSR Instructions
- Interrupt Handling
- RV32M Extension
- Out-of-Order Execution
- Branch Target Buffer

---

## 👨‍💻 Author

**Shubham Pathak**  
Electronics and Communication Engineering  
National Institute of Technology Hamirpur

---

## 📜 License

This project is released under the MIT License.

---

⭐ If you found this project useful, consider giving it a star!
