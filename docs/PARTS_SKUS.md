# Reference Parts Lists (2024–2025 Class)

These are proven, high-end component selections for AI + virtualization. Verify latest revisions and compatibility (BIOS/QVL) at purchase time.

## Build 1: Workstation Tower — Intel W790 (Xeon W-3400)
- Motherboard: ASUS Pro WS W790-ACE or W790-SAGE SE (workstation)
- CPU: Intel Xeon W-3475X (36C) or W-3495X (56C)
- Memory: DDR5 ECC RDIMM — 8×64 GB (512 GB) or 8×128 GB (1 TB), JEDEC 4800–5600 MT/s
  - Vendors: Samsung, Micron, SK hynix server-grade ECC RDIMM
- Storage (OS): 1× 1 TB NVMe Gen4/Gen5 M.2 (workstation-grade)
- Storage (Scratch): 2× 2 TB NVMe Gen4/Gen5 M.2 on CPU lanes
- Storage (Persistent): 2× 4 TB NVMe/U.2 in RAID-1 or RAID-10
- Networking: Onboard 10GbE or PCIe 25/100GbE (Intel E810 / Mellanox ConnectX)
- PSU: 1200–1600 W 80+ Platinum/Titanium (headroom for accelerators)
- Cooling: 360 mm AIO or top-tier air; ensure strong VRM airflow
- Chassis: High-airflow workstation tower with multiple front intakes

BIOS Preset:
- Enable Intel Turbo Boost + Speed Shift; VT-x/VT-d
- Disable deep C-states; disable PCIe ASPM
- Memory interleaving enabled; NUMA enabled

## Build 2: Workstation Tower — AMD Threadripper Pro (WRX80/WRX90)
- Motherboard: ASUS Pro WS WRX90 class (DDR5 ECC RDIMM) when available; otherwise ASUS Pro WS WRX80E-SAGE SE WIFI or Supermicro M12SWA-TF (DDR4 ECC RDIMM)
- CPU: Threadripper Pro 5995WX (64C) or WRX90-class successor
- Memory: DDR5/DDR4 ECC RDIMM per board gen — recommended 8×32 GB (256 GB) or 8×64 GB (512 GB)
- Storage (M.2-only):
  - OS: 1× 2 TB NVMe Gen4 M.2 (TLC, high endurance)
  - Scratch: 2× 4 TB NVMe Gen4 M.2 on CPU lanes
  - Persistent: 2× 8 TB NVMe Gen4 M.2 (mirror)
  - PCIe→M.2 carriers: ASUS Hyper M.2 x16 Gen5 or HighPoint SSD7540 (requires board bifurcation/support)
- Networking: Dual-port 100GbE (NVIDIA ConnectX-6 Dx or ConnectX-7)
- PSU: 1600–2000 W 80+ Titanium (for 4× RTX 6000 Ada)
- Cooling: 360 mm AIO + directed VRM airflow; high-CFM intake fans
- Chassis: Workstation tower validated for 4× double-slot GPUs

BIOS Preset:
- Enable SVM/IOMMU; Performance Boost on
- PBO with conservative Curve Optimizer (−10 to −20 per core)
- Disable deep C-states; disable ASPM
- Channel interleaving on

## Build 3: Rack Server — AMD EPYC SP5 (Genoa)
- Motherboard/Platform: Supermicro H13 single-socket SP5 or dual-socket variants
- CPU: EPYC 9654 (96C) or 9554 (64C) depending on budget
- Memory: DDR5 ECC RDIMM — 8×64 GB (512 GB) up to 16×128 GB (2 TB)
- Storage (OS): 2× SATA/NVMe mirrored (server-grade)
- Storage (Data): U.2/U.3 NVMe bays; plan RAID-10 for endurance
- Networking: Dual 25/100GbE; ensure SR-IOV and RoCE support if needed
- PSU/Chassis: Redundant PSUs in 2U/4U chassis; strong front-to-back airflow
- Cooling: Server fans with validated acoustic profile if in office

BIOS Preset:
- NUMA enabled; IOMMU on
- Preferred PCIe bifurcation for NVMe density
- Disable deep C-states; power profile set to performance

## RAM Selection (ECC RDIMM)
- Choose JEDEC-stable ECC RDIMM from Samsung/Micron/SK hynix matching board QVL
- Prefer 2DPC only if required; single-rank vs dual-rank per channel per board guidance
- Populate all channels symmetrically for bandwidth

## NVMe Choices
- Workstation: High-end Gen4/Gen5 (Corsair MP700, Crucial T700, WD SN850X, Samsung 990 Pro)
- Server: Enterprise U.2/U.3 (Solidigm D7 series, Samsung PM9A3/PM9D3, Kioxia CM7)

## Network Adapters
- NVIDIA/Mellanox ConnectX-6 Dx or ConnectX-7 dual 100GbE QSFP; Intel E810 for 25/100GbE as alternative

## Notes
- For GPU/accelerator plans, ensure PCIe slot spacing and airflow; verify 12VHPWR connectors if needed
- Always verify BIOS version supports your CPU stepping and memory density

## Tower-200K AMD (Quick SKU Guidance)
- GPUs: 4× NVIDIA RTX 6000 Ada 48 GB (blower/workstation design)
- NIC: 1× NVIDIA ConnectX-6 Dx or ConnectX-7 dual 100GbE (QSFP); matching DACs/optics
- M.2 Carriers: 1–2× ASUS Hyper M.2 x16 Gen5 or HighPoint SSD7540
- NVMe: Mix of 2 TB (OS), 4 TB (scratch), 8 TB (mirror) Gen4 TLC drives (e.g., Crucial T700/WD SN850X/Samsung 990 Pro-class); prefer heatsinked versions
- PSU: 1600–2000 W Titanium single unit; consider dual-PSU bracket if needed
