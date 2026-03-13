# 🛰️ 3U CubeSat Design for Earth Observation Mission

![Mission](https://img.shields.io/badge/Mission-Earth%20Observation-blue)
![Orbit](https://img.shields.io/badge/Orbit-500km%20SSO-green)
![Status](https://img.shields.io/badge/Status-Final%20Year%20Project-orange)
![Tools](https://img.shields.io/badge/Tools-STK%20%7C%20MATLAB%20%7C%20Simulink-purple)

> ** B.Tech Project — Aerospace Engineering**
> Systems-level design of a 3U CubeSat for multispectral Earth observation at 500 km Sun-Synchronous Orbit.

---

## 📌 Mission Overview

| Parameter | Value |
|-----------|-------|
| Satellite Class | 3U CubeSat (10×10×34 cm) |
| Mission | Multispectral Earth Observation |
| Orbit | 500 km Sun-Synchronous (SSO) |
| Inclination | 97.4° |
| Orbital Period | 94.6 minutes |
| Ground Sampling Distance | 15 m |
| Swath Width | 87.5 km |
| Target Region | India (Agriculture & Flood Monitoring) |
| Design Mass | 1.35 kg (< 4 kg limit) |
| Total Power Generated | 23.4 W |

---

## 🗂️ Repository Structure

```
cubesat-mission/
│
├── 📄 README.md                        ← You are here
│
├── 📁 docs/
│   └── CubeSat_Mission_Design_Report.docx   ← Full project report
│
├── 📁 matlab_scripts/
│   ├── power_budget.m                  ← EPS analysis + battery sizing
│   ├── link_budget.m                   ← S-band downlink link budget
│   ├── adcs_simulation.m               ← PD attitude controller sim
│   └── orbital_analysis.m              ← Ground track + coverage
│
│
└── 📁 results/
    ├── power_analysis.png              ← EPS plots (run power_budget.m)
    ├── link_budget.png                 ← Link margin vs elevation
    ├── adcs_simulation.png             ← Attitude error convergence
    ├── ground_track.png                ← Orbital ground track
    ├── stk_3d_orbit.png                ← STK 3D orbit view
    ├── stk_ground_track.png            ← STK coverage map
    └── stk_access_report.png           ← Ground station access times
```

---

## 🔧 Subsystems Designed

### ☀️ Power Subsystem (EPS)
- Triple-junction GaAs solar cells, η = 28%
- Deployable panels, effective area = 0.08 m²
- 10 Wh Li-Ion battery (20% DoD design)
- Power margin: **270%**

### 🎯 Attitude Control (ADCS)
- 3-axis reaction wheels + magnetorquers
- PD controller: Kp = 0.01, Kd = 0.001
- Pointing accuracy: **±0.3°** (requirement: ±0.5°)
- Settling time: < 120 seconds

### 📡 Communications
- S-band downlink @ 1 Mbps, 2.2 GHz
- UHF TT&C @ 9.6 kbps
- S-band link margin: **+5.2 dB** ✓
- Ground station: Bengaluru, India

### 🌡️ Thermal Analysis
- Hot case: all components < +42°C ✓
- Cold case: all components > −12°C ✓
- MLI blankets + Kapton heaters for battery

### 📷 Payload (Camera)
- Multispectral: RGB + NIR (4 bands)
- GSD: 15 m at 500 km
- Swath: 87.5 km
- Mass: 150 g, Power: 4 W

---

## 🚀 How to Run MATLAB Scripts

```bash
# 1. Clone the repository
git clone https://github.com/varadaraut31/CubeSat-Mission-Design.git
cd CubeSat-Mission-Design

# 2. Open MATLAB and navigate to matlab_scripts/
# 3. Run each script:
```

```matlab
% In MATLAB:
run('matlab_scripts/power_budget.m')       % EPS analysis
run('matlab_scripts/link_budget.m')        % Link budget
run('matlab_scripts/adcs_simulation.m')    % ADCS PD sim
run('matlab_scripts/orbital_analysis.m')   % Ground track
```

Results (PNG plots) will be saved to the `results/` folder.

---


**Key STK setup:**
- Propagator: J2Perturbation
- Sensor: Simple Conic, 5° half-angle, nadir-pointing
- Coverage grid: India (5°N–35°N, 67°E–97°E)
- Ground station: Bengaluru (12.97°N, 77.59°E)

---

## 📊 Key Results

| Subsystem | Result | Margin |
|-----------|--------|--------|
| Power | 23.4 W generated vs 6.3 W avg | 270% ✓ |
| Battery | 10 Wh, 20% DoD eclipse | >50% ✓ |
| ADCS | ±0.3° pointing accuracy | 0.2° margin ✓ |
| S-band Link | +5.2 dB downlink margin | >3 dB ✓ |
| Thermal | All within limits | Hot & cold ✓ |
| Mass | 1.35 kg total | 65% under 4 kg ✓ |
| Coverage | ~94% of India in 3 days | Meets requirement ✓ |

---

## 🛠️ Tools Used

| Tool | Purpose |
|------|---------|
| AGI STK 12 | Orbital simulation, coverage, access times |
| MATLAB R2023b | Power, link budget, ADCS simulation |
| Simulink | ADCS block diagram modelling |
| Microsoft Excel | Mass & power budget tables |

---

## 📚 References

1. Wertz, Everett & Puschell — *Space Mission Engineering: The New SMAD* (2011)
2. CubeSat Design Specification Rev 13 — Cal Poly SLO (2014)
3. Larson & Wertz — *Space Mission Analysis and Design*, 3rd ed.
4. AGI STK Documentation v12 — Analytical Graphics Inc.
5. Gilmore — *Spacecraft Thermal Control Handbook* (2002)

---

## 👤 Author

**Varadaraut**
GitHub: [@varadaraut31](https://github.com/varadaraut31)

---


