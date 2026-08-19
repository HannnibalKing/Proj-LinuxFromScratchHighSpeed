# LFSHS - Arch Resource-Oriented AI System

## Project Overview
An Arch-based, reproducible Linux image for high-performance AI workloads. LFSHS keeps Arch's signed packages, rolling kernel, and `archiso` workflow while adding a measurable resource-orchestration layer for NUMA memory, huge pages, CPU performance hints, and workload isolation.

This project is no longer pursuing a second independent Linux distribution toolchain. The system layer is Arch; the project-specific work is the resource policy, observability, and workload experiments around it.

## Architecture Goals
- **Minimum Latency**: Sub-microsecond context switching
- **Maximum Throughput**: Optimized for matrix operations and tensor computations
- **Thermal Efficiency**: Advanced clocking algorithms to prevent thermal throttling
- **Memory Bandwidth**: Optimized for high-speed DDR5 and cache coherency
- **Reproducibility**: Build an installable image from an ArchISO profile and pinned package inputs
- **Measured Adaptation**: Change policies only when telemetry demonstrates a benefit

## Target Hardware
- High-end CPUs: Intel Xeon Scalable (Sapphire Rapids+), AMD EPYC (Genoa+)
- Architectures: x86-64-v4 (AVX-512, AVX-512VNNI, AVX-512BF16)
- Memory: DDR5-4800+ with ECC
- Cache: Optimized for L3 cache sizes 64MB+

## Key Features
1. **ArchISO image**: Reproducible Arch-based live/install image
2. **Resource leases**: Workloads request `latency`, `throughput`, or `memory-dense` policies instead of changing global state
3. **Memory tiers**: NUMA-aware placement, transparent huge pages, explicit HugeTLB pools, and opt-in KSM experiments
4. **CPU hinting**: EPP/EPB and cpufreq controls through supported kernel interfaces, with hardware capability detection
5. **Evidence loop**: `perf`, `turbostat`, PSI, NUMA, and memory telemetry are recorded alongside benchmark results

## Build Philosophy
The image is built with Arch's `archiso` and packages are built with Arch's clean package workflow. `-march=native` is not applied globally because it would make packages non-portable; hardware-specific tuning belongs in explicitly named benchmark packages or a machine-local rebuild profile.

## Project Structure
```
LFSHS/
├── sources/          # Downloaded source tarballs
├── build/           # ArchISO and package build scripts
├── archiso/         # ArchISO profile and airootfs files
├── config/          # Kernel and system configurations
├── docs/            # Architecture, experiments, and theory
├── init/            # Minimal init system
└── tools/           # Build tools and utilities
```

## Build the Arch Image

Run the build on an Arch Linux host or an Arch container/VM with `archiso` installed:

```bash
sudo pacman -S --needed archiso
sudo ./build/build-archiso.sh
```

The output is written to `out/`. The current build produced `out/lfshs-0.1.0-x86_64.iso` (SHA-256 `6A972588C21270A1A772A30CDDCA55037399CE9054CBCAAF2B28E02E3EC62727`). The image has been UEFI-boot tested in QEMU through the LFSHS boot menu; test the live guest before installing it on hardware.
After first boot, enable the adaptive policy explicitly with `sudo systemctl enable --now lfshs-resource-orchestrator.service`.

### Docker build path

On Windows with Docker Desktop running, build from the project root:

```powershell
docker build -f build/Dockerfile.archiso -t lfshs-archiso .
docker run --rm --privileged -v "${PWD}:/workspace" lfshs-archiso
```

WSL Ubuntu alone is not sufficient because `mkarchiso` and Arch package signing tools must run inside an Arch environment.

See [docs/ARCH-RESOURCE-DESIGN.md](docs/ARCH-RESOURCE-DESIGN.md) for the resource model and experiment plan.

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
