# Theoretical Processor Clocking Mathematics

## Fundamental Clock Theory

### 1. Base Clock and Multipliers

**CPU Frequency**:
```
f_cpu = f_bclk × multiplier
```

Where:
- f_bclk = Base clock (typically 100 MHz)
- multiplier = CPU multiplier (e.g., 35 for 3.5 GHz)

**All-Core Turbo**:
```
f_turbo(n_active) = f_base × m_turbo(n_active)
```

Where m_turbo decreases as n_active cores increases.

### 2. Clock Distribution and Jitter

**Clock Period**:
```
T = 1/f
```

**Clock Jitter** (standard deviation of clock edges):
```
σ_jitter = √(σ_thermal² + σ_supply² + σ_phase²)
```

**Maximum Clock Frequency with Jitter**:
```
f_max = 1/(T_logic + 3σ_jitter + T_setup + T_hold)
```

For 3nm process:
- T_logic ≈ 20 ps (critical path delay)
- σ_jitter ≈ 2 ps
- T_setup + T_hold ≈ 5 ps

```
f_max = 1/(20 + 6 + 5) ps = 1/31 ps ≈ 32 GHz (theoretical)
```

Practical limit: ~6 GHz due to power/thermal constraints.

### 3. Phase-Locked Loop (PLL) Dynamics

**PLL Transfer Function**:
```
H(s) = (K_d × K_v × F(s)) / (s + K_d × K_v × F(s))
```

Where:
- K_d = Phase detector gain
- K_v = VCO gain
- F(s) = Loop filter transfer function

**Lock Time**:
```
t_lock ≈ (2π × BW_pll) / ζω_n²
```

Where:
- ζ = Damping ratio (typically 0.707 for critical damping)
- ω_n = Natural frequency

### 4. Voltage-Frequency Relationship

**MOSFET Delay**:
```
τ = (C_L × V_dd) / (k(V_dd - V_th)^α)
```

Where:
- C_L = Load capacitance
- V_dd = Supply voltage
- V_th = Threshold voltage
- k = Technology constant
- α = Velocity saturation index (1.3-2.0)

**Frequency-Voltage Curve**:
```
f(V) = k_tech × (V - V_th)^α / V
```

**Minimum Voltage for Frequency**:
```
V_min(f) = V_th + (f × V / k_tech)^(1/α)
```

For modern processors (α ≈ 1.3):
```
V_min(f) = V_th + (f × V / k_tech)^0.77
```

### 5. Dynamic Power and Thermal Management

**Switching Power**:
```
P_sw = α × C_eff × V_dd² × f × N_gates
```

Where:
- α = Activity factor (0.1-0.3 for typical workloads, 0.4-0.6 for AI)
- C_eff = Effective capacitance
- N_gates = Number of switching gates

**Short-Circuit Power**:
```
P_sc = β × V_dd × I_peak × f × N_gates
```

**Leakage Power** (temperature dependent):
```
P_leak = V_dd × I_leak × N_transistors
I_leak = I_0 × e^((V_dd - V_th)/(n × V_t)) × e^(T/T_0)
```

Where:
- V_t = Thermal voltage ≈ 26 mV at room temp
- n = Subthreshold slope factor (1.3-1.5)
- T_0 = Reference temperature

**Total Power**:
```
P_total(V, f, T) = P_sw(V,f) + P_sc(V,f) + P_leak(V,T)
```

### 6. Thermal Dynamics

**Heat Transfer Equation**:
```
∂T/∂t = α∇²T + q̇/ρc_p
```

Where:
- α = Thermal diffusivity (m²/s)
- q̇ = Heat generation rate (W/m³)
- ρ = Density (kg/m³)
- c_p = Specific heat (J/kg·K)

**1D Approximation** (through heatspreader):
```
T_die = T_ambient + P × (R_die-case + R_case-sink + R_sink-ambient)
```

**Thermal Resistance**:
```
R_thermal = L / (k × A)
```

**For Time-Dependent**:
```
T(t) = T_∞ + (T_0 - T_∞) × e^(-t/τ_thermal)
```

Where:
```
τ_thermal = R_thermal × C_thermal
```

Typical values:
- τ_thermal ≈ 1-5 seconds (package to heatsink)
- τ_die ≈ 10-100 ms (junction to case)

### 7. Turbo Boost Algorithm

**Intel Turbo Boost**:
```
P_turbo(n, t) = P_TDP + (P_max - P_TDP) × e^(-t/τ_turbo) × g(n)
```

Where:
- P_TDP = Thermal Design Power
- P_max = Maximum turbo power
- τ_turbo = Turbo time constant (typically 28 seconds)
- g(n) = Core count penalty function

**Core Count Penalty**:
```
g(n) = max(0, 1 - k × (n - 1))
```

Typical k ≈ 0.05-0.10

**Frequency Selection**:
```
f_turbo = min(f_max_turbo, f_thermal, f_power, f_current)
```

Where:
```
f_thermal = f_base × (T_max - T_current) / (T_max - T_base)
f_power = f_base × √(P_limit / P_current)
f_current = f_base × (I_max / I_current)
```

### 8. Precision Boost Overdrive (AMD)

**Effective Frequency**:
```
f_effective = f_base × (1 + β_EDC × β_TDC × β_PPT)
```

Where:
- β_EDC = EDC (Electrical Design Current) headroom
- β_TDC = TDC (Thermal Design Current) headroom  
- β_PPT = PPT (Package Power Tracking) headroom

Each β ∈ [0, 1] based on utilization vs. limit.

### 9. Undervolting Optimization

**Performance per Watt**:
```
η(V) = f(V) / P(V)
```

**Optimal Voltage**:
```
V_opt = arg max η(V) = arg max f(V)/P(V)
```

Taking derivative and setting to zero:
```
dη/dV = (P × df/dV - f × dP/dV) / P² = 0
```

This gives:
```
df/dV / f = dP/dV / P
```

For power P ∝ V² × f(V):
```
dP/dV = 2V × f + V² × df/dV
```

**Optimal Undervolting** (empirical approximation):
```
V_opt ≈ V_nominal - (0.05 to 0.15V)
```

Verify stability: stress test for 24+ hours.

### 10. Clock Gating and Power Gating

**Clock Gating Efficiency**:
```
P_gated = P_normal × (1 - α × η_gate)
```

Where:
- α = Fraction of idle time
- η_gate = Gating efficiency (0.90-0.95)

**Power Gating Transition Energy**:
```
E_transition = C_domain × V_dd² + E_restore
```

**Breakeven Time**:
```
t_breakeven = E_transition / (P_active - P_gated)
```

Typical: 10-100 μs for power gating to be beneficial.

### 11. Instruction Per Cycle (IPC) vs Frequency

**Performance**:
```
MIPS = IPC × f / 10⁶
```

**AI Workload IPC** (heavily vectorized):
```
IPC_AI ≈ IPC_scalar × (1 + γ × SIMD_width / 4)
```

Where γ ≈ 0.7-0.9 (vectorization efficiency).

**Memory-Bound Performance**:
```
IPC_memory-bound = min(IPC_compute, BW_mem / (bytes_per_instruction × f))
```

### 12. Harmonic Oscillator Model for Core Frequency

**Coupled Oscillator Equation** (for multi-core sync):
```
d²f_i/dt² + γ df_i/dt + ω_0²f_i = Σ K_ij(f_j - f_i)
```

Where:
- f_i = Frequency deviation of core i
- γ = Damping coefficient
- ω_0 = Natural frequency
- K_ij = Coupling constant between cores i and j

**Steady-State Solution** (all cores at same frequency):
```
f_steady = (Σ K_ij × f_j) / (Σ K_ij)
```

### 13. Quantum Effects in Modern Processors

**Gate Leakage** (quantum tunneling):
```
I_gate = A × e^(-B/E_ox)
```

Where:
- E_ox = Electric field in gate oxide
- A, B = Technology-dependent constants

**Threshold Voltage Variation** (Random Dopant Fluctuation):
```
σ(V_th) = C / √(W × L × N_a)
```

Where:
- W, L = Transistor width and length
- N_a = Acceptor concentration
- C = Technology constant

### 14. Advanced Clocking Strategies

#### Adaptive Clocking
```
f(t+Δt) = f(t) + K_p × e(t) + K_i × ∫e(τ)dτ + K_d × de/dt
```

Where e(t) = U_target - U(t) (utilization error).

#### Predictive Clocking (Machine Learning Based)
```
f_predict(t+τ) = Σ w_i × φ_i(history(t))
```

Where φ_i are feature functions of historical load.

#### Race-to-Idle
```
f_optimal = f_max  when active
f_optimal = f_min  when possible
```

Energy: E = P(f_max) × t_active_fast < P(f_low) × t_active_slow

## Practical Frequency Scaling Table

| Cores Active | Base (GHz) | Turbo (GHz) | Power (W) | Efficiency |
|--------------|------------|-------------|-----------|------------|
| 1            | 2.5        | 5.0         | 25        | 100%       |
| 4            | 2.5        | 4.5         | 85        | 84%        |
| 8            | 2.5        | 4.2         | 150       | 78%        |
| 16           | 2.5        | 3.8         | 240       | 72%        |
| 32           | 2.5        | 3.5         | 350       | 68%        |
| 64           | 2.5        | 3.2         | 500       | 64%        |

## Summary of Critical Equations

### Power-Performance
```
P(f) = C × V(f)² × f + P_leak(T)
V(f) = V_th + k × f^(1/α)
T(P) = T_amb + R_th × P
```

### Turbo Duration
```
t_max_turbo = τ × ln(P_turbo / (P_turbo - P_TDP))
```

### Efficiency Optimum
```
f_efficient = arg max (Performance / Power)
            ≈ 0.6 × f_max (empirical for AI workloads)
```

### Thermal Throttling Threshold
```
T_throttle = T_max - safety_margin
f_sustained = f_base × (TDP / P(f_turbo))^(1/3)
```
