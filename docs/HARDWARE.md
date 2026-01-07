# Hardware Recommendations for High-End AI + Virtualization

This guide outlines two proven platforms (Intel and AMD) for hosting virtual machines and AI workloads, focusing on stability, ECC memory, PCIe bandwidth, and thermal capacity. Model availability evolves; verify current revisions before purchase.

## Build A (Intel Workstation: Xeon W-3400 on W790)
- **CPU**: Intel Xeon W-3495X (56C) or W-3475X (36C)
  - Pros: High single-thread turbo, robust AVX-512 + VNNI, large L3 cache
  - Notes: Better for mixed workloads with heavy SIMD
- **Motherboard**: ASUS Pro WS W790-ACE/W790-SAGE SE (workstation), Supermicro X13 series (workstation/server)
  - Features: ECC RDIMM DDR5, many PCIe 5.0 x16 slots, IPMI (server boards)
- **Memory (RAM)**: DDR5 ECC RDIMM
  - Capacity: 256–512 GB typical; 1 TB+ if budget allows
  - Speed: Vendor-supported JEDEC (e.g., DDR5-4800/5600 RDIMM); prioritize capacity and stability over max clocks
  - Tip: Populate all channels symmetrically for bandwidth
- **Storage**: NVMe PCIe 4.0/5.0 SSDs
  - Layout: OS on small fast NVMe; separate RAID-1/RAID-10 for datasets
  - Example: 2× 2 TB Gen4/Gen5 NVMe for scratch; 2× 4 TB for persistent
- **Cooling**: 360 mm AIO or high-end air + case with strong front-to-back airflow
- **PSU**: 1200–1600 W Platinum/Titanium (headroom for accelerators)
- **Chassis**: Workstation tower with good PCIe card clearance and airflow

## Build B (AMD Workstation: Threadripper Pro on WRX80/WRX90)
- **CPU**: AMD Ryzen Threadripper Pro 5995WX (64C) [WRX80]
  - Pros: Massive core count, strong memory bandwidth; good for many VMs
  - Notes: AVX-512 varies by generation; focus on core throughput
- **Motherboard**: ASUS Pro WS WRX80 (late 2024), Supermicro WRX80; newer WRX90-class likely available—verify ECC RDIMM and PCIe slots
- **Memory (RAM)**: DDR4/DDR5 ECC RDIMM depending on gen
  - Capacity: 256–512 GB or higher
  - Tip: Fill channels per board manual; TR Pro excels with many DIMMs
- **Storage**: Same NVMe strategy; AMD often provides more CPU PCIe lanes for multiple drives/GPU/accelerators
- **Cooling/PSU/Chassis**: Similar to Intel build; ensure VRM cooling for sustained boost

## Build C (Server-Class: AMD EPYC SP5 Genoa or Intel Xeon Scalable)
- **Use Case**: Rack-mounted virtualization + AI inference with strict uptime
- **Boards**: Supermicro H13 (EPYC SP5), Supermicro X13 (Xeon Scalable)
- **Memory**: DDR5 ECC RDIMM only; target 512 GB–2 TB
- **Pros**: IPMI, robust NUMA, many PCIe slots; ideal for multi-VM and pass-through

## RAM Selection Tips
- Prefer ECC RDIMM for reliability and large capacities.
- Use vendor Qualified Vendor Lists (QVL) for the chosen board.
- Prioritize channel population symmetry; bandwidth matters for AI.
- For workstation boards with UDIMM: use JEDEC-stable kits; XMP/EXPO is less relevant for ECC RDIMM.

## Storage Layout Best Practices
- OS: Small NVMe (500 GB–1 TB)
- Scratch: Fast NVMe for temp datasets and checkpoints
- Persistent: RAID-1/10 NVMe or SAS/SATA array for resilience
- Filesystems: ext4 or xfs; mount with `noatime` for reduced write overhead

## Networking
- Dual 10/25/100GbE depending on VM density and dataset streaming
- Consider SR-IOV-capable NICs (Intel E810, Mellanox ConnectX) for VM pass-through

## Virtualization Considerations
- CPUs: Enable VT-x/VT-d (Intel) or SVM/IOMMU (AMD) in BIOS
- Memory: Size RAM for worst-case VM concurrency; leave headroom
- NUMA: Pin VMs to sockets; allocate memory from local NUMA node
- Storage: Use virtio or NVMe pass-through; isolate IO-bound VMs

## Accelerators (Optional)
- Plan PCIe lanes for GPUs/NPUs/AI cards; ensure adequate spacing and airflow
- Use PCIe bifurcation features on boards that support it

## Purchasing Checklist
- Board QVL for ECC RDIMM modules
- BIOS revision supports your CPU stepping
- PSU has enough connectors/rails for GPUs and drives
- Chassis airflow and card clearance match your expansions
- Confirm warranty/support for workstation vs server parts

## Pros/Cons Summary
- Intel W790: Strong AVX-512/VNNI; excellent workstation boards
- TR Pro: Huge core counts and lanes; stellar for many VMs
- EPYC/Xeon server: Best reliability, IPMI, and scaling; rack required

## Notes on "Best"
Hardware evolves quickly. The above references reflect top-tier options broadly available by late 2024. In 2026, verify newer revisions (e.g., WRX90-series boards, updated W790/Pro WS lines, Supermicro X13/H13 refreshes) that keep ECC RDIMM, PCIe 5.0, and strong VRMs.

## Reference Parts Lists
For concrete component picks and variations, see [docs/PARTS_SKUS.md](PARTS_SKUS.md).
