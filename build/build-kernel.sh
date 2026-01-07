#!/bin/bash
# LFSHS Kernel Configuration Builder
# Optimized for AI workloads on high-end CPUs

set -e

# Version information
KERNEL_VERSION="6.12.6"
KERNEL_MAJOR="6.x"

# Build configuration
export MAKEFLAGS="-j$(nproc)"
export CFLAGS="-march=native -mtune=native -O3 -pipe -flto"
export CXXFLAGS="${CFLAGS}"

echo "=========================================="
echo "LFSHS Kernel Build System"
echo "Target: AI-Optimized High-Performance"
echo "Kernel: ${KERNEL_VERSION}"
echo "=========================================="

# Download kernel if not present
if [ ! -f "linux-${KERNEL_VERSION}.tar.xz" ]; then
    echo "Downloading Linux kernel ${KERNEL_VERSION}..."
    wget https://cdn.kernel.org/pub/linux/kernel/v${KERNEL_MAJOR}/linux-${KERNEL_VERSION}.tar.xz
    wget https://cdn.kernel.org/pub/linux/kernel/v${KERNEL_MAJOR}/linux-${KERNEL_VERSION}.tar.sign
fi

# Extract
echo "Extracting kernel source..."
tar -xf linux-${KERNEL_VERSION}.tar.xz
cd linux-${KERNEL_VERSION}

# Apply our optimized configuration
echo "Applying LFSHS optimizations..."

# Start with minimal config
make allnoconfig

# Enable essential features via script
cat > .config-lfshs << 'EOF'
# LFSHS AI-Optimized Kernel Configuration

# Architecture - x86-64-v4 minimum
CONFIG_X86_64=y
CONFIG_64BIT=y
CONFIG_X86_X2APIC=y
CONFIG_X86_TSC=y
CONFIG_X86_CMPXCHG64=y
CONFIG_X86_CMOV=y
CONFIG_X86_POPCNT=y
CONFIG_X86_TSC_RELIABLE=y

# CPU Features - Modern only
CONFIG_PROCESSOR_SELECT=y
CONFIG_CPU_SUP_INTEL=y
CONFIG_CPU_SUP_AMD=y
# Disable legacy CPUs
CONFIG_M486=n
CONFIG_M586=n
CONFIG_M686=n

# Enable modern instruction sets
CONFIG_X86_AVX=y
CONFIG_X86_AVX2=y
CONFIG_X86_AVX512=y

# CPU Frequency Scaling
CONFIG_CPU_FREQ=y
CONFIG_CPU_FREQ_STAT=y
CONFIG_CPU_FREQ_DEFAULT_GOV_PERFORMANCE=y
CONFIG_CPU_FREQ_GOV_PERFORMANCE=y
CONFIG_CPU_FREQ_GOV_ONDEMAND=y
CONFIG_CPU_FREQ_GOV_SCHEDUTIL=y
CONFIG_X86_ACPI_CPUFREQ=y
CONFIG_X86_INTEL_PSTATE=y

# Advanced CPU Power Management
CONFIG_X86_AMD_PSTATE=y
CONFIG_X86_INTEL_TURBO=y
CONFIG_X86_INTEL_EPB=y

# Scheduler Optimizations
CONFIG_SCHED_MC=y
CONFIG_SCHED_SMT=y
CONFIG_SCHED_CORE=y
CONFIG_FAIR_GROUP_SCHED=y
CONFIG_CFS_BANDWIDTH=y

# High-resolution timers (critical for AI)
CONFIG_HIGH_RES_TIMERS=y
CONFIG_TICK_ONESHOT=y
CONFIG_NO_HZ_FULL=y
CONFIG_NO_HZ_IDLE=y
CONFIG_NO_HZ=y

# NUMA Support
CONFIG_NUMA=y
CONFIG_AMD_NUMA=y
CONFIG_X86_64_ACPI_NUMA=y
CONFIG_NUMA_BALANCING=y
CONFIG_NUMA_BALANCING_DEFAULT_ENABLED=y

# Memory Management - Optimized for large memory
CONFIG_SPARSEMEM=y
CONFIG_SPARSEMEM_VMEMMAP=y
CONFIG_TRANSPARENT_HUGEPAGE=y
CONFIG_TRANSPARENT_HUGEPAGE_ALWAYS=y
CONFIG_HUGETLBFS=y
CONFIG_HUGETLB_PAGE=y

# Disable unnecessary features
CONFIG_SUSPEND=n
CONFIG_HIBERNATION=n
CONFIG_PM_SLEEP=n
CONFIG_SOUND=n
CONFIG_DRM=n
CONFIG_FB=n
CONFIG_WIRELESS=n
CONFIG_WLAN=n
CONFIG_BT=n

# Network - Minimal
CONFIG_NET=y
CONFIG_INET=y
CONFIG_PACKET=y
CONFIG_UNIX=y
CONFIG_NETDEVICES=y
CONFIG_ETHERNET=y

# Storage - Essential only
CONFIG_BLK_DEV=y
CONFIG_BLK_DEV_SD=y
CONFIG_SCSI=y
CONFIG_SCSI_MOD=y
CONFIG_ATA=y
CONFIG_SATA_AHCI=y
CONFIG_NVME_CORE=y
CONFIG_BLK_DEV_NVME=y

# Filesystems - Minimal
CONFIG_EXT4_FS=y
CONFIG_EXT4_USE_FOR_EXT2=y
CONFIG_TMPFS=y
CONFIG_PROC_FS=y
CONFIG_SYSFS=y
CONFIG_DEVTMPFS=y
CONFIG_DEVTMPFS_MOUNT=y

# Disable debugging (performance)
CONFIG_DEBUG_KERNEL=n
CONFIG_DEBUG_INFO=n
CONFIG_FTRACE=n
CONFIG_KPROBES=n

# Security - Minimal overhead
CONFIG_SECURITY=n
CONFIG_SECCOMP=y

# Performance events
CONFIG_PERF_EVENTS=y
CONFIG_PERF_EVENTS_INTEL_UNCORE=y
CONFIG_PERF_EVENTS_INTEL_RAPL=y
CONFIG_PERF_EVENTS_INTEL_CSTATE=y

# PCIe for accelerators
CONFIG_PCI=y
CONFIG_PCIEPORTBUS=y
CONFIG_PCIEASPM=n  # Disable ASPM for latency

# SMP Support
CONFIG_SMP=y
CONFIG_NR_CPUS=512  # Support up to 512 cores

# Optimize for throughput
CONFIG_PREEMPT_NONE=y
CONFIG_PREEMPT_VOLUNTARY=n
CONFIG_PREEMPT=n

# Cache optimizations
CONFIG_X86_L1_CACHE_SHIFT=6  # 64 bytes

# IRQ and CPU isolation
CONFIG_IRQ_TIME_ACCOUNTING=y
CONFIG_CPU_ISOLATION=y

EOF

# Merge our config
./scripts/kconfig/merge_config.sh .config .config-lfshs

# Build kernel
echo "Building kernel with optimizations..."
make -j$(nproc) \
    KCFLAGS="-O3 -march=native -mtune=native -flto" \
    bzImage modules

echo "Kernel build complete!"
echo "Image: arch/x86/boot/bzImage"
