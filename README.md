# LFSHS - Linux From Scratch High-Performance AI System

## Project Overview
An ultra-lean Linux From Scratch distribution specifically engineered for extreme performance on high-end CPUs running AI workloads. Built from the ground up with cutting-edge kernel optimizations and mathematical precision.

## Architecture Goals
- **Minimum Latency**: Sub-microsecond context switching
- **Maximum Throughput**: Optimized for matrix operations and tensor computations
- **Thermal Efficiency**: Advanced clocking algorithms to prevent thermal throttling
- **Memory Bandwidth**: Optimized for high-speed DDR5 and cache coherency

## Target Hardware
- High-end CPUs: Intel Xeon Scalable (Sapphire Rapids+), AMD EPYC (Genoa+)
- Architectures: x86-64-v4 (AVX-512, AVX-512VNNI, AVX-512BF16)
- Memory: DDR5-4800+ with ECC
- Cache: Optimized for L3 cache sizes 64MB+

## Key Features
1. **Latest Kernel**: Linux 6.12+ with real-time patches
2. **CPU Microarchitecture Tuning**: Architecture-specific optimizations
3. **Minimal Runtime**: No unnecessary services or daemons
4. **AI-Optimized Libraries**: Custom-compiled BLAS, MKL alternatives
5. **Advanced Power Management**: Custom CPU governor for AI workloads

## Build Philosophy
Every component is compiled with:
- `-march=native -mtune=native`
- `-O3 -flto -fuse-linker-plugin`
- Profile-Guided Optimization (PGO) where applicable
- Link-Time Optimization (LTO) throughout

## Project Structure
```
LFSHS/
├── sources/          # Downloaded source tarballs
├── build/           # Build scripts and configurations
├── config/          # Kernel and system configurations
├── docs/            # Mathematical models and theory
├── init/            # Minimal init system
└── tools/           # Build tools and utilities
```

## Hardware & Clocking
- Recommended platforms and parts: see [docs/HARDWARE.md](docs/HARDWARE.md)
- Concrete component picks: see [docs/PARTS_SKUS.md](docs/PARTS_SKUS.md)
- Architecture and frequency clocking tips: see [docs/CLOCKING_GUIDE.md](docs/CLOCKING_GUIDE.md)

### Prebuilt Variants
- High-end tower, 256 GB ECC, accelerators, $200k budget: [docs/BUILDS/TOWER_200K.md](docs/BUILDS/TOWER_200K.md)

## Version Information
- **Target Kernel**: 6.12.6 (January 2026)
- **GCC Version**: 14.1.0+
- **Glibc Version**: 2.40+
- **Build Date**: January 6, 2026
