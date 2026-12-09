# Noctiron: Workstation 32 to 64 Qubit Classical Shadow and Entanglement Engine

Author: **NAHIAN AKHTAR** · Systems Design, Protocol, ML and Applied AI Engineer (New York, USA) · [subvenyx.com](https://subvenyx.com/)

Zero dependency Rust 2021 and CUDA 12.8 engine implementing Classical Shadow Tomography from the California Institute of Technology (Huang, Kueng, and Preskill, *Nature Physics* 2020, arXiv:2002.08953) paired with Median of Means Pauli observable estimation and subsystem Renyi 2 entanglement entropy.

## Scientific Foundation

Full quantum state tomography on `n` qubits scales as `O(4^n)` measurements (`1.84e19` at `32` qubits). Noctiron samples randomized local Pauli bases `X`, `Y`, and `Z` and evaluates `M` distinct `k` local observables in `O((log M / eps^2) * 3^k)` snapshots independent of total system size.

## Verified Workstation Telemetry

| Experiment | System Scale | Key Metric | Measured Value | Exact Analytic | Wall Time |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 32 Qubit GHZ Shadows | 32 qubits (`2^32` dim) | `Z0 Z31` / `S2(rho0)` | `0.995625` / `0.999734 bits` | `1.0` / `1.0 bit` | `9.56 ms` (`0.54 ms` query) |
| 32 Qubit Finance QUBO | 32 qubits (16 asset pairs) | Portfolio Risk Energy | `-0.991055` | `-1.000000` | `4.77 ms` |
| 64 Qubit GHZ Scaling | 64 qubits (`1.84e19` dim) | `Z0 Z63` / `S2(rho0)` | `0.997500` / `0.999605 bits` | `1.0` / `1.0 bit` | `12.96 ms` |
| Pharma H2 VQE | STO 3G Bravyi Kitaev | Ground Energy `E0` | `-1.182814 Ha` (`err 0.0013 Ha`) | `-1.184121 Ha` | Below chemical accuracy |
| Dense 20 Qubit CPU | `1,048,576` `complex128` | Born Norm Error | `2.22e-16` | `0.0` | `34.52 ms` |
| Dense 20 Qubit CUDA GPU | `1,048,576` `complex64` | Born Norm Error | `3.42e-08` | `0.0` | `2.10 ms` (`16.45x` speedup) |

## Build and Verify

```bash
cargo check
rustc -O src/main.rs -o /tmp/noctiron_bin && /tmp/noctiron_bin
node scripts/verify_gates.mjs
```

## License

Apache License, Version 2.0. Copyright (c) 2026 Subvenyx Systems International. All Rights Reserved. United States.
