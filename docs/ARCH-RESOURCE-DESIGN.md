# Arch Resource-Oriented Design

## Direction

LFSHS is an Arch-derived image built with `archiso`. Arch supplies the signed package base, rolling kernel, package manager, and image tooling. LFSHS supplies a policy layer that coordinates CPU hints, NUMA placement, memory pools, and measurements around a workload rather than changing the entire machine permanently.

## Resource leases

A workload declares one of three profiles:

- `latency`: prefer local memory, performance CPU hints, low background scanning, and isolated CPUs when configured.
- `throughput`: allow larger CPU ranges, transparent huge pages, parallel workers, and higher memory bandwidth utilization.
- `memory-dense`: enable explicitly mergeable pages and KSM experiments, with a rollback threshold based on copy-on-write faults and CPU cost.

A lease records the requested profile, start time, CPU and NUMA masks, memory policy, and before/after telemetry. The lease can be revoked without rebooting. Global sysctl changes are avoided where a per-process or cgroup control exists.

## RAM strategy

1. Use NUMA-local allocation first; use interleave only for workloads that demonstrate better bandwidth from it.
2. Prefer transparent huge pages for general workloads. Reserve HugeTLB pages only for applications that explicitly request them and can tolerate pinned memory.
3. Mark model weights or identical read-mostly buffers mergeable with `madvise(MADV_MERGEABLE)` only when the benchmark shows positive memory profit.
4. Keep KSM disabled by default. Enable it per experiment and watch `pages_sharing`, `pages_volatile`, `cow_ksm`, and process CPU time.
5. Treat zram as a pressure valve, not a performance feature. It should prevent catastrophic memory pressure, not hide an undersized machine.

## CPU register and hardware-hint strategy

The first implementation uses supported interfaces instead of writing arbitrary model-specific registers:

- CPU capability discovery from CPUID and sysfs.
- CPU performance hints through `amd_pstate` or `intel_pstate` and EPP/EPB interfaces when available.
- `cpupower`, `turbostat`, and `x86_energy_perf_policy` for control and measurement.
- `perf_event_open` and tracepoints for instruction, cache, branch, frequency, and stall measurements.

Direct MSR access is an opt-in research backend only. It must declare the CPU vendor/model, register number, bit mask, expected range, rollback value, and a thermal/power abort condition. The default image never writes raw MSRs.

The interesting experiment is a feedback loop: select a resource lease, sample IPC, LLC misses, memory bandwidth, package power, temperature, PSI, and NUMA misses, then adjust only one hint at a time. A result is valid only if it improves a fixed workload and survives a cold-run comparison.

## Initial experiment matrix

| Experiment | Variables | Success signal | Abort signal |
| --- | --- | --- | --- |
| NUMA locality | local vs interleave | higher tokens/sec or lower p99 latency | NUMA misses or p99 regression |
| Huge pages | THP modes and explicit 2M pool | fewer TLB misses | allocation failures or fragmentation |
| KSM | off vs mergeable model buffers | lower resident memory | rising `cow_ksm` or CPU overhead |
| EPP/EPB | performance, balance, power | better work per joule at target latency | temperature or package power limit |
| CPU isolation | shared vs isolated worker set | lower scheduler latency | lower total throughput |

## Non-goals

- No claim that one policy is optimal for every CPU or workload.
- No global `-march=native` rebuild of the entire Arch system.
- No disabling of security mitigations as a default optimization.
- No boot-time reservation of most RAM without a measured workload requirement.

## Sources

- ArchISO: https://wiki.archlinux.org/title/Archiso
- Arch build system: https://wiki.archlinux.org/title/Arch_build_system
- CPU frequency scaling: https://wiki.archlinux.org/title/CPU_frequency_scaling
- HugeTLB pages: https://docs.kernel.org/admin-guide/mm/hugetlbpage.html
- Kernel Samepage Merging: https://docs.kernel.org/admin-guide/mm/ksm.html
