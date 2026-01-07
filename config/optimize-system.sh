#!/bin/bash
# LFSHS System Configuration
# Apply runtime optimizations for AI workloads

set -e

echo "=========================================="
echo "LFSHS System Optimizer"
echo "Configuring for AI Computing"
echo "=========================================="

# CPU Configuration
configure_cpu() {
    echo "[CPU] Applying performance settings..."
    
    # Set performance governor
    for cpu in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
        echo "performance" > "$cpu"
    done
    
    # Disable CPU frequency scaling (lock to max)
    for cpu in /sys/devices/system/cpu/cpu*/cpufreq; do
        if [ -f "$cpu/scaling_min_freq" ]; then
            max_freq=$(cat "$cpu/scaling_max_freq")
            echo "$max_freq" > "$cpu/scaling_min_freq"
        fi
    done
    
    # Disable C-states (prevent CPU sleep)
    for state in /sys/devices/system/cpu/cpu*/cpuidle/state*/disable; do
        [ -f "$state" ] && echo 1 > "$state"
    done
    
    # Enable turbo boost
    if [ -f /sys/devices/system/cpu/intel_pstate/no_turbo ]; then
        echo 0 > /sys/devices/system/cpu/intel_pstate/no_turbo
    fi
    
    # AMD performance boost
    if [ -f /sys/devices/system/cpu/cpufreq/boost ]; then
        echo 1 > /sys/devices/system/cpu/cpufreq/boost
    fi
    
    echo "  ✓ Performance governor enabled"
    echo "  ✓ Frequency locked to maximum"
    echo "  ✓ C-states disabled"
    echo "  ✓ Turbo boost enabled"
}

# Memory Configuration
configure_memory() {
    echo "[Memory] Optimizing memory subsystem..."
    
    # Disable swap
    swapoff -a 2>/dev/null || true
    
    # Transparent Huge Pages
    echo "always" > /sys/kernel/mm/transparent_hugepage/enabled
    echo "always" > /sys/kernel/mm/transparent_hugepage/defrag
    
    # VM tuning
    sysctl -w vm.swappiness=0
    sysctl -w vm.dirty_ratio=80
    sysctl -w vm.dirty_background_ratio=50
    sysctl -w vm.dirty_expire_centisecs=3000
    sysctl -w vm.vfs_cache_pressure=50
    
    # NUMA balancing
    sysctl -w kernel.numa_balancing=1
    sysctl -w vm.zone_reclaim_mode=0
    
    # Overcommit (allow large allocations)
    sysctl -w vm.overcommit_memory=1
    
    echo "  ✓ Swap disabled"
    echo "  ✓ Huge pages enabled"
    echo "  ✓ NUMA balancing active"
}

# Network Configuration
configure_network() {
    echo "[Network] Optimizing network stack..."
    
    # Increase buffer sizes
    sysctl -w net.core.rmem_max=134217728
    sysctl -w net.core.wmem_max=134217728
    sysctl -w net.core.rmem_default=16777216
    sysctl -w net.core.wmem_default=16777216
    sysctl -w net.ipv4.tcp_rmem="4096 87380 134217728"
    sysctl -w net.ipv4.tcp_wmem="4096 65536 134217728"
    
    # TCP optimizations
    sysctl -w net.ipv4.tcp_congestion_control=bbr
    sysctl -w net.core.default_qdisc=fq
    sysctl -w net.ipv4.tcp_fastopen=3
    sysctl -w net.ipv4.tcp_slow_start_after_idle=0
    
    echo "  ✓ Network buffers increased"
    echo "  ✓ BBR congestion control enabled"
}

# IRQ Configuration
configure_irq() {
    echo "[IRQ] Optimizing interrupt handling..."
    
    # Stop irqbalance if running
    killall irqbalance 2>/dev/null || true
    
    # Pin IRQs to first 4 CPUs (0-3)
    # Leave remaining CPUs for compute
    for irq in /proc/irq/*/smp_affinity; do
        echo "f" > "$irq" 2>/dev/null || true
    done
    
    echo "  ✓ IRQs pinned to CPUs 0-3"
    echo "  ✓ CPUs 4+ reserved for compute"
}

# Scheduler Configuration  
configure_scheduler() {
    echo "[Scheduler] Tuning process scheduler..."
    
    # Reduce scheduler migration cost
    sysctl -w kernel.sched_migration_cost_ns=5000000
    
    # Disable auto NUMA balancing migration delay
    sysctl -w kernel.numa_balancing_scan_delay_ms=1000
    
    # Increase scheduling latency for throughput
    sysctl -w kernel.sched_latency_ns=24000000
    sysctl -w kernel.sched_min_granularity_ns=10000000
    sysctl -w kernel.sched_wakeup_granularity_ns=15000000
    
    echo "  ✓ Scheduler optimized for throughput"
}

# I/O Configuration
configure_io() {
    echo "[I/O] Optimizing disk I/O..."
    
    # Set I/O scheduler to none for NVMe
    for disk in /sys/block/nvme*/queue/scheduler; do
        echo "none" > "$disk" 2>/dev/null || true
    done
    
    # For SATA, use mq-deadline
    for disk in /sys/block/sd*/queue/scheduler; do
        echo "mq-deadline" > "$disk" 2>/dev/null || true
    done
    
    # Increase read-ahead
    for disk in /sys/block/*/queue/read_ahead_kb; do
        echo "4096" > "$disk" 2>/dev/null || true
    done
    
    echo "  ✓ I/O schedulers optimized"
    echo "  ✓ Read-ahead increased"
}

# Security (minimal for performance)
configure_security() {
    echo "[Security] Minimal security overhead..."
    
    # Disable spectre/meltdown mitigations (if acceptable)
    # Uncomment if you trust your workload
    # echo 0 > /sys/devices/system/cpu/vulnerabilities/*/
    
    # Disable audit
    auditctl -e 0 2>/dev/null || true
    
    echo "  ✓ Audit disabled"
}

# Display current configuration
show_status() {
    echo ""
    echo "=========================================="
    echo "System Status"
    echo "=========================================="
    
    # CPU info
    echo "CPU Model: $(cat /proc/cpuinfo | grep "model name" | head -1 | cut -d':' -f2 | xargs)"
    echo "CPU Cores: $(nproc)"
    echo "Governor: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor)"
    
    # Frequency
    cur_freq=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq)
    max_freq=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq)
    echo "Current Frequency: $((cur_freq / 1000)) MHz"
    echo "Maximum Frequency: $((max_freq / 1000)) MHz"
    
    # Memory
    total_mem=$(grep MemTotal /proc/meminfo | awk '{print $2}')
    echo "Total Memory: $((total_mem / 1024 / 1024)) GB"
    
    # Huge pages
    hp_total=$(grep HugePages_Total /proc/meminfo | awk '{print $2}')
    echo "Huge Pages: $hp_total"
    
    # NUMA nodes
    numa_nodes=$(ls -d /sys/devices/system/node/node* 2>/dev/null | wc -l)
    echo "NUMA Nodes: $numa_nodes"
    
    echo "=========================================="
}

# Main execution
main() {
    if [ "$EUID" -ne 0 ]; then
        echo "Error: Must run as root"
        exit 1
    fi
    
    configure_cpu
    configure_memory
    configure_network
    configure_irq
    configure_scheduler
    configure_io
    configure_security
    
    show_status
    
    echo ""
    echo "System optimized for AI workloads!"
    echo ""
}

main "$@"
