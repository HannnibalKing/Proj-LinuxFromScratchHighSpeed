# Architecture & Frequency Clocking Tips

This guide focuses on reliable, sustained performance for AI and virtualization.

## BIOS/UEFI Settings
- **Enable virtualization**: Intel VT-x/VT-d or AMD SVM/IOMMU
- **Power/Turbo**:
  - Intel: `Intel Turbo Boost` on; `Intel Speed Shift` enabled
  - AMD: `Performance Boost` on; consider PBO (with adequate cooling)
- **C-States**: Disable deep C-states for lowest latency (keep shallow C1 if needed)
- **PCIe ASPM**: Disable to reduce latency (slightly higher power)
- **Memory Interleaving**: Enable channel/socket interleaving for bandwidth
- **NUMA**: Leave enabled; pin workloads for locality

## DVFS & Governors
- Use `performance` governor for compute nodes
- Lock `scaling_min_freq` to `scaling_max_freq` to avoid oscillation on critical cores
- Consider `nohz_full` and `isolcpus` kernel args (see BUILD_GUIDE) for dedicated compute cores

## Undervolting & Power Limits
- **Intel (XTU/BIOS)**:
  - Apply small negative V/F curve offset (e.g., −50 to −100 mV) on core/cache
  - Verify stability with long stress tests (24h)
- **AMD (PBO Curve Optimizer)**:
  - Negative curve values per core (e.g., −10 to −30) to improve efficiency
  - Raise PPT/TDC/EDC only if cooling/power allow

## Memory Tuning
- ECC RDIMM: Stick to JEDEC timings for reliability
- Populate all memory channels; prefer symmetric DIMM counts per socket
- Transparent Huge Pages: Set to `always` for large tensor workloads

## Thermal Strategy
- Use large AIOs or high-end air coolers; ensure VRM heatsinks receive airflow
- Keep case pressure slightly positive with high intake CFM
- Monitor CPU diode temps, VRM, and DIMM temps under sustained loads

## Stability Testing
- Run mixed AVX-512/FMA, memory-bandwidth, and I/O tests
- Check error logs (MCEs) for ECC events
- Ensure no thermal throttling during 30–60 minute heavy kernels

## Practical Clocking Targets
- Aim for **sustained** all-core frequency near 0.6–0.8× of max single-core turbo
- Favor efficiency: often modest undervolt + strong cooling outperforms raw overclock

## Linux Runtime
- Apply system optimizer: see [config/optimize-system.sh](../config/optimize-system.sh)
- Pin compute workloads to isolated CPUs with `taskset` or `cset`
- Use `numactl --cpunodebind=... --membind=...` for locality

## Math References
- See detailed derivations in [docs/PROCESSOR_CLOCKING_THEORY.md](PROCESSOR_CLOCKING_THEORY.md)
