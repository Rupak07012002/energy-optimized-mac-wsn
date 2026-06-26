# P112 – An Energy Optimized Medium Access Control Scheme for Cluster-based WSN with Data Prioritized Nodes

**Amrita School of Computing, Amrita Vishwa Vidyapeetham, Bengaluru Campus**  
**B.Tech – Computer Science and Engineering | Final Year Project – Phase 1**  
**December 2023**

---

## 👥 Team Members

| Reg. No.          | Name             |
|-------------------|------------------|
| BL.EN.U4CSE20132  | Pulipati Kushank |
| BL.EN.U4CSE20142  | Rupak N.S.       |

**Guide:** Ms. Sreevidya B., Assistant Professor (Sr. Grade), Dept. of CSE

---

## 📌 Abstract

Wireless Sensor Networks (WSNs) are central to applications such as surveillance, border security, intrusion detection, wildlife monitoring, and patient monitoring. A key challenge in WSNs is balancing real-time, energy-intensive data transmission with energy optimization to extend the network lifetime.

This project proposes an **Energy Optimized MAC Scheme** that classifies sensor nodes into two categories:
- Nodes with **emergency/priority data**
- Nodes with **standard/routine traffic**

To handle both categories efficiently, **CSMA/CA** (Carrier Sense Multiple Access / Collision Avoidance) and **TDMA** (Time Division Multiple Access) are combined into a hybrid MAC protocol. Modifications are made at both the **MAC layer** (IEEE 802.11 backoff mechanism) and the **PHY layer** (transmission power based on Friis Free Space Propagation) within the **NS-2 simulator**.

---

## 🔬 System Overview

### Key Modifications

#### MAC Layer (mac-802_11.cc)
- Eliminates unnecessary DIFS wait before first transmission when `BO >= DIFS`
- Eliminates DIFS wait before each backoff resume when `RB >= DIFS`
- Reduces idle listening and collision overhead

#### PHY Layer (wireless_phy.cc)
- Dynamically adjusts transmission power based on distance between nodes
- Uses the **Friis Free Space Path Loss** equation
- Reduces `Pt_consume_` when distance is small → significant energy savings

### Algorithm Summary

**MAC 802.11 (Modified Backoff):**
```
1. N  → rand(0, CW)           // Back-off time initialization (slots)
2. Rtime → N * slot_time       // Back-off time (µs)
3. If (Rtime < DIFS):
       Wait for channel free for DIFS
4. Do:
       Wait a slot_time
       If (channel free during whole slot):
           N → N - 1
       Else (channel busy):
           If (Rtime < DIFS): Wait for DIFS
   While (N > 0)
5. Transmit
```

**PHY 802.11 (Power-Distance Adaptation):**
```
1. distance → Friis(Pt_consume_, Pr_consume_)
2. If (distance > 150):
       distance → distance - 50
       Pr_consume_ = Friis(Pt_consume_, distance)
       Pt_consume_ = Friis(Pr_consume_, distance)
3. Transmit
```

---

## 📁 Repository Structure

```
P112-Energy-Optimized-MAC-WSN/
│
├── README.md                      ← You are here
├── SETUP.md                       ← Full NS-2 setup & run guide
├── .gitignore
│
├── docs/                          ← Project documents
│   ├── P112-Report.docx           ← Full project report
│   ├── P112-Abstract-Final.docx   ← Final approved abstract
│   ├── P112-Abstract-Rupak.docx   ← Draft abstract
│   ├── P112-Approval-Deck.pptx    ← Approval presentation
│   ├── P112-IEEE-Report.doc       ← IEEE formatted report
│   └── AI-Check-Report.docx       ← AI plagiarism check report
│
├── simulation/                    ← NS-2 simulation files
│   ├── mac-802_11_modified.cc     ← Modified MAC layer source
│   ├── wireless_phy_modified.cc   ← Modified PHY layer source
│   ├── wsn_simulation.tcl         ← Main TCL simulation script
│   └── run_simulation.sh          ← One-click simulation runner
│
├── scripts/                       ← Analysis & plotting scripts
│   ├── parse_trace.awk            ← AWK script to parse NS-2 trace
│   ├── plot_results.py            ← Python plotting script
│   └── analyze_energy.sh          ← Shell script for energy analysis
│
├── results/                       ← Simulation output placeholder
│   ├── README.md
│   └── sample_trace.tr            ← Sample trace output
│
└── papers/                        ← Reference research papers
    ├── final-papers/              ← Primary references used in report
    ├── mac-layer-papers/          ← MAC protocol references
    └── wsn-papers/                ← WSN domain references
```

---

## ⚙️ Requirements

| Tool         | Version       | Purpose                    |
|--------------|---------------|----------------------------|
| Ubuntu       | 16.04 or 18.04 | Recommended OS            |
| NS-2         | 2.35          | Network simulator          |
| GCC/G++      | 4.8 or above  | Compiling NS-2 C++ files   |
| Python       | 3.6+          | Plotting simulation results |
| AWK          | GNU awk       | Trace file parsing          |
| Gnuplot (opt)| 5.x           | Alternative plotting        |

---

## 🚀 Quick Start

See [`SETUP.md`](SETUP.md) for the complete step-by-step guide.

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/P112-Energy-Optimized-MAC-WSN.git
cd P112-Energy-Optimized-MAC-WSN

# 2. Install NS-2 (Ubuntu)
sudo apt-get install ns2

# 3. Run the simulation
cd simulation
chmod +x run_simulation.sh
./run_simulation.sh

# 4. Analyze results
cd ../scripts
python3 plot_results.py
```

---

## 📊 Results Summary

| Metric                | Baseline (Default NS-2) | Proposed Scheme |
|-----------------------|-------------------------|-----------------|
| Delay                 | Lower                   | Slightly Higher |
| Packet Delivery Ratio | Baseline                | Improved        |
| Remaining Energy      | Baseline                | Significantly Higher |

> The proposed scheme shows improved PDR and energy conservation at the cost of a marginal increase in delay — an acceptable trade-off for energy-critical WSN deployments.

---

## 📚 Key References

1. Kumar et al., "A Comprehensive Study of IoT and WSN MAC Protocols," *IEEE Access*, 2018.
2. Y.W. Kuo, K.J. Liu, "Enhanced Sensor MAC Protocol for WSNs in NS-2," *IEEE Systems Journal*, 2015.
3. S. Henna et al., "A fair contention access scheme for WBANs," *Sensors*, 2017.
4. Rasheed et al., "ECM-MAC: Efficient Collision Mitigation MAC," *IEEE Access*, 2021.
5. Adhyapok & Sarma, "Review on QoS Aware MAC Protocols," *ICCSEA*, 2020.

See full reference list in [`docs/P112-Report.docx`](docs/P112-Report.docx).

---

## 📄 License

This project is submitted as an academic Final Year Project at Amrita Vishwa Vidyapeetham. All research papers in `/papers` are property of their respective publishers and are included for academic reference only.
