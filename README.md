# Fast Sign Detection for RNS $\{2^{n+1}-1,\; 2^n-1,\; 2^n\}$

Software (Python) and hardware (synthesizable Verilog-2001 RTL) implementations of the fast parallel Residue Number System (RNS) sign detection algorithm for the moduli set $\{2^{n+1}-1,\; 2^n-1,\; 2^n\}$ ($n \ge 2$).

## Reference

This project implements the algorithm and hardware architecture proposed in:

> M. Xu, Z. Bian, and R. Yao, [**"Fast Sign Detection Algorithm for the RNS Moduli Set $\{2^{n+1}-1, 2^n-1, 2^n\}$,"**](https://doi.org/10.1109/TVLSI.2014.2308014) *IEEE Transactions on Very Large Scale Integration (VLSI) Systems*, vol. 23, no. 2, pp. 379–383, Feb. 2015.

## Architecture

```mermaid
flowchart LR
    X1["x1 (n+1 bits)"] --> PREP["~{x1[n-2:0], x1[n]}"]
    X1 -->|"x1[n-1:0]"| CMP["comparator_unit"]
    X1 -->|"x1[n]"| WGEN["W = g_comp | (p_comp & ~x1[n])"]
    X2["x2 (n bits)"] --> CSA["csa_mod2n"]
    X2 --> CMP
    X3["x3 (n bits)"] --> CSA
    PREP --> CSA
    CSA -->|"S, C"| CG["carry_generation"]
    CMP -->|"p_comp, g_comp"| WGEN
    CG -->|"p_group, g_group, p_msb"| POST["post_processing"]
    WGEN -->|"W"| POST
    POST --> OUT["sign_bit"]

    classDef ioInput fill:#dbeafe,stroke:#2563eb,color:#1e3a8a,stroke-width:1.5px
    classDef unit fill:#e0e7ff,stroke:#4f46e5,color:#1e1b4b,stroke-width:1.5px
    classDef logic fill:#fef3c7,stroke:#d97706,color:#78350f,stroke-width:1.5px
    classDef ioOutput fill:#dcfce7,stroke:#16a34a,color:#14532d,stroke-width:1.5px

    class X1,X2,X3 ioInput
    class CSA,CG,CMP,POST unit
    class PREP,WGEN logic
    class OUT ioOutput
```

## Structure

```text
FastSignDetection/
├── rtl/        # Synthesizable Verilog-2001 hardware modules
├── tb/         # Top-level self-checking testbench & test vectors
└── python/     # Python software model, test vector generator, & example script
```

## Usage

### Software Implementation (Python)

Implements the algorithm in pure Python (standard library only) with an `RNS` helper, test vector generator, and runnable example:

```bash
cd python
python example.py
```

Regenerate `tb/testcase.csv`:

```bash
cd python
python -m src.testgen --n 16 --count 100 --seed 42
```

### Hardware Implementation (Verilog)

Implements the parallel CSA, prefix carry-generation, prefix comparator, and post-processing architecture in synthesizable Verilog-2001.

Simulate with **Vivado CLI** *(on Windows PowerShell, use `(Get-ChildItem rtl\*.v, tb\tb_sign_detection_top.v).FullName` instead of `rtl/*.v tb/tb_sign_detection_top.v`)*:

```bash
xvlog rtl/*.v tb/tb_sign_detection_top.v
xelab tb_sign_detection_top -s tb_sign_detection_top_sim
xsim tb_sign_detection_top_sim -runall
```

## License

Licensed under the [MIT License](LICENSE).
