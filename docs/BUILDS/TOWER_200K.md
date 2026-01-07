# Tower Build — High-End AI + Virtualization (Budget: $200k)

Goal: AMD workstation tower optimized for Linux From Scratch AI workloads with 4× RTX 6000 Ada, M.2-only storage, and 100GbE. Target RAM requested is ~200 GB; practical ECC RDIMM steps favor 256 GB for channel symmetry and bandwidth.

## Summary
- Form factor: Workstation tower (high-airflow)
- CPU platform: AMD Threadripper Pro (WRX90 preferred; WRX80 if DDR4-era)
- Memory: 256 GB ECC RDIMM (8×32 GB) with headroom to 512 GB
- Accelerators: 4× NVIDIA RTX 6000 Ada (48 GB each)
- Networking: Dual-port 100GbE (Mellanox/NVIDIA ConnectX)
- Storage: M.2-only NVMe (OS + scratch + persistent) via onboard M.2 and PCIe→M.2 carriers
- PSU: 1600–2000 W Platinum/Titanium (tower), evaluate dual-PSU or rack if sustained full-load on all GPUs
- Budget: Up to $200k including accelerators; Option B may push chassis/thermal limits in a tower

Note on 200 GB RAM: ECC RDIMM capacities are typically 16/32/64/128 GB. Exact 200 GB is non-standard and suboptimal for channel symmetry. Recommended: 256 GB (8×32 GB) or 192 GB (6×32 GB, but avoid uneven channels). This sheet specifies 256 GB.

---

## Platform Choice

### AMD Workstation Platform (Selected)
- Motherboard: ASUS Pro WS WRX90-class (DDR5 ECC RDIMM) when available; otherwise ASUS Pro WS WRX80E-SAGE SE WIFI or Supermicro M12SWA-TF (DDR4 ECC RDIMM)
- CPU: Threadripper Pro 5995WX (64 cores) or WRX90-generation successor
- Memory: 256 GB ECC RDIMM (8×32 GB) — DDR5 for WRX90, DDR4-3200 for WRX80

This platform integrates cleanly with the LFSHS kernel/toolchain tuning and offers abundant PCIe lanes for 4× GPUs + 100GbE + M.2 carriers.

---

## Accelerators

### Accelerators — 4× NVIDIA RTX 6000 Ada (Selected)
- Pros: Workstation-ready cooling, stable in towers, strong FP16/FP32/TF32; excellent for inference and fine-tuning
- Notes: Ensure 4× double-wide spacing and strong front intake airflow; consider risers or slot planning
- Optional: Add 1× low-power display GPU if you want compute GPUs headless

---

## Networking
- Primary NIC: NVIDIA ConnectX-6 Dx or ConnectX-7, dual-port 100GbE (QSFP)
  - Pick DACs vs SR optics per switch reach; validate PCIe lane mapping
- Management: Onboard 10GbE (board-dependent) or add Intel X550-T2 10GbE (RJ45)

---

## Storage Layout (M.2-only)
- OS: 1× 2 TB NVMe Gen4 M.2 (workstation-grade TLC, high endurance)
- Scratch (datasets/checkpoints): 2× 4 TB NVMe Gen4 M.2 on CPU lanes (striped or independent)
- Persistent: 2× 8 TB NVMe Gen4 M.2 in RAID-1 (mirror)
- PCIe→M.2 carriers: ASUS Hyper M.2 x16 Gen5 Card or HighPoint SSD7540 to host multiple M.2 on a single x16 slot (requires PCIe bifurcation/support)
- Filesystems: ext4 or xfs; mount with `noatime`

---

## Power & Cooling
- PSU: 1600–2000 W 80+ Titanium (single high-rail). Four RTX 6000 Ada (~300 W each) + TR Pro CPU (~280 W) can approach 1.6–1.7 kW under peak; size with ~20% headroom
- CPU Cooling: 360 mm AIO or top-end air; direct VRM airflow
- GPU Cooling: High CFM front intakes; unobstructed GPU intakes; optional side intake if chassis supports
- Case: Workstation tower verified for 4× double-slot GPUs (e.g., Supermicro SuperWorkstation-class tower or similar)

---

## BIOS/UEFI Preset (AMD)
- Virtualization: Enable SVM/IOMMU
- Power/Turbo: AMD Performance Boost ON; PBO with modest Curve Optimizer (−10 to −20/core) if thermals allow
- C-States: Disable deep C-states; keep shallow if needed
- PCIe ASPM: Disable for lowest latency
- Memory: Enable channel/socket interleaving; ECC ON; stick to JEDEC timings for RDIMM stability
- NUMA: Enabled (pair with `numactl` and CPU pinning)

Cross-reference: [docs/CLOCKING_GUIDE.md](../CLOCKING_GUIDE.md)

---

## Bill of Materials (Representative)

### Platform (AMD)
- Motherboard: ASUS Pro WS WRX90 (when available) or WRX80E-SAGE SE WIFI / Supermicro M12SWA-TF (QVL-checked)
- CPU: TR Pro 5995WX class
- Memory: 8×32 GB ECC RDIMM (256 GB total)

### Accelerators
- 4× NVIDIA RTX 6000 Ada 48 GB

### Networking
- 1× Mellanox ConnectX-6 Dx or ConnectX-7 (dual-port 100GbE)
- 1× Intel X550-T2 10GbE (if needed), optics/DAC cables as required

### Storage (M.2-only)
- 1× 2 TB NVMe Gen4 M.2 (OS)
- 2× 4 TB NVMe Gen4 M.2 (scratch)
- 2× 8 TB NVMe Gen4 M.2 (persistent mirror)
- 1–2× PCIe x16→M.2 carriers (ASUS Hyper M.2 x16 Gen5 / HighPoint SSD7540)

### Power/Cooling/Chassis
- 1× 1600 W Titanium PSU
- 1× 360 mm AIO + high-airflow fans
- Workstation tower supporting 4× double-slot GPUs

---

## Cost Guidance
- Platform (board + CPU + 256 GB ECC RDIMM): ~$8–15k
- Storage (NVMe mix): ~$3–6k depending on enterprise choices
- Networking (100GbE NIC + optics): ~$2–6k
- Accelerators:
  - Option A: ~$35–40k (4× RTX 6000 Ada)
  - Option B: Market-dependent; may exceed tower practicality and dominate budget
- Chassis/PSU/cooling: ~$1.5–3k

Estimated total: ~$60–80k (platform + 4× RTX 6000 Ada + 100GbE + M.2 storage), leaving headroom up to $200k for larger RAM (512 GB/1 TB), additional NVMe, or a chassis/PSU upgrade.

---

## LFSHS Integration Checklist
1. Flash to latest motherboard BIOS supporting chosen CPU and RDIMM density
2. Configure BIOS with the preset above
3. Install base Linux host to stage LFSHS build (or netboot to installer)
4. Follow [docs/BUILD_GUIDE.md](../BUILD_GUIDE.md) to build toolchain and kernel
5. Apply kernel parameters for isolation and low latency (see BUILD_GUIDE)
6. Run [config/optimize-system.sh](../../config/optimize-system.sh) post-boot
7. For GPU workflows, install vendor drivers and AI libs (OpenBLAS/oneDNN or CUDA/cuDNN as applicable)

---

## Notes & Risks
- Exact 200 GB RAM target is non-standard; 256 GB is advised
- H100 PCIe in towers requires careful thermal validation; consider short-depth rack if pursuing Option B
- For multi-GPU training, inter-GPU bandwidth and airflow are critical; plan slot spacing and NIC placement
