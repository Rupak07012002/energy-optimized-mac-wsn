# SETUP.md – Complete Setup & Run Guide

## P112: Energy Optimized MAC Scheme for Cluster-based WSN

---

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Install NS-2 on Ubuntu](#install-ns-2-on-ubuntu)
3. [Apply Project Modifications to NS-2](#apply-project-modifications)
4. [Run the Simulation](#run-the-simulation)
5. [Analyze the Output](#analyze-the-output)
6. [Plot the Results](#plot-the-results)
7. [Troubleshooting](#troubleshooting)

---

## 1. Prerequisites

**Recommended OS:** Ubuntu 16.04 LTS or Ubuntu 18.04 LTS (64-bit)

> ⚠️ NS-2.35 does not officially support Ubuntu 20.04+. Use Ubuntu 16.04/18.04 or run a Docker container (see Troubleshooting section).

Make sure the following packages are installed:

```bash
sudo apt-get update
sudo apt-get install -y \
  gcc-4.8 g++-4.8 \
  build-essential \
  libx11-dev \
  libxt-dev \
  xorg-dev \
  libxmu-headers \
  libxmu-dev \
  perl \
  tcl8.5 \
  tcl8.5-dev \
  tk8.5 \
  tk8.5-dev \
  python3 \
  python3-pip \
  gawk \
  curl
```

Install Python plotting dependencies:

```bash
pip3 install matplotlib pandas numpy
```

---

## 2. Install NS-2 on Ubuntu

### Step 1: Download NS2 All-in-One Package

```bash
cd ~
wget https://downloads.sourceforge.net/project/nsnam/allinone/ns-allinone-2.35/ns-allinone-2.35.tar.gz
tar -xzvf ns-allinone-2.35.tar.gz
cd ns-allinone-2.35
```

### Step 2: Set GCC Version to 4.8

```bash
sudo update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-4.8 50
sudo update-alternatives --install /usr/bin/g++ g++ /usr/bin/g++-4.8 50
```

### Step 3: Fix Known Compile Errors (NS-2.35 on modern Linux)

Edit the linkstate file to fix a compile error:

```bash
# Fix ambiguous overload in linkstate
sed -i 's/void eraseAll() { erase(baseMap::begin(), baseMap::end()); }/void eraseAll() { this->erase(this->begin(), this->end()); }/' \
  ns-allinone-2.35/ns-2.35/linkstate/ls.h
```

### Step 4: Build NS-2

```bash
cd ~/ns-allinone-2.35
./install
```

This takes 10–20 minutes. When complete you should see:
```
Ns-allinone package has been installed successfully.
```

### Step 5: Set Environment Variables

Add these lines to your `~/.bashrc`:

```bash
# NS-2 Environment Variables
export PATH="$PATH:$HOME/ns-allinone-2.35/bin:$HOME/ns-allinone-2.35/tcl8.5.10/unix:$HOME/ns-allinone-2.35/tk8.5.10/unix"
export LD_LIBRARY_PATH="$HOME/ns-allinone-2.35/otcl-1.14:$HOME/ns-allinone-2.35/lib"
export TCL_LIBRARY="$HOME/ns-allinone-2.35/tcl8.5.10/library"
```

Reload your shell:

```bash
source ~/.bashrc
```

### Step 6: Verify Installation

```bash
ns
% puts "NS-2 is working!"
% exit
```

You should see: `NS-2 is working!`

---

## 3. Apply Project Modifications to NS-2

The two modified source files in `simulation/` replace the corresponding NS-2 files.

### MAC Layer Modification

```bash
# Backup original
cp ~/ns-allinone-2.35/ns-2.35/mac/mac-802_11.cc \
   ~/ns-allinone-2.35/ns-2.35/mac/mac-802_11.cc.bak

# Copy the project's modified version
cp simulation/mac-802_11_modified.cc \
   ~/ns-allinone-2.35/ns-2.35/mac/mac-802_11.cc
```

### PHY Layer Modification

```bash
# Backup original
cp ~/ns-allinone-2.35/ns-2.35/mobile/wireless_phy.cc \
   ~/ns-allinone-2.35/ns-2.35/mobile/wireless_phy.cc.bak

# Copy the project's modified version
cp simulation/wireless_phy_modified.cc \
   ~/ns-allinone-2.35/ns-2.35/mobile/wireless_phy.cc
```

### Recompile NS-2

```bash
cd ~/ns-allinone-2.35/ns-2.35
make clean
make -j$(nproc)
```

If successful:
```
make[1]: Leaving directory '~/ns-allinone-2.35/ns-2.35'
```

---

## 4. Run the Simulation

Navigate to the simulation folder:

```bash
cd simulation/
chmod +x run_simulation.sh
./run_simulation.sh
```

Or run manually:

```bash
ns wsn_simulation.tcl
```

Expected output:
```
Starting WSN Simulation...
Number of nodes: 20
Simulation time: 100s
Running modified MAC+PHY...
Trace file generated: output/wsn_trace.tr
NAM file generated:   output/wsn_animation.nam
Simulation complete.
```

### View Network Animation (optional)

```bash
nam output/wsn_animation.nam
```

---

## 5. Analyze the Output

Parse the trace file for key metrics:

```bash
cd scripts/
chmod +x analyze_energy.sh
./analyze_energy.sh ../simulation/output/wsn_trace.tr
```

Parse with AWK:

```bash
awk -f parse_trace.awk ../simulation/output/wsn_trace.tr
```

Sample output:
```
=== WSN Simulation Analysis ===
Total Packets Sent    : 1540
Total Packets Received: 1478
Packet Delivery Ratio : 95.97%
Average Delay (s)     : 0.0043
Average Remaining Energy (J): 0.812
```

---

## 6. Plot the Results

```bash
cd scripts/
python3 plot_results.py
```

This generates three graphs saved as PNG files in `results/`:

- `results/delay_comparison.png` – Delay vs time
- `results/pdr_comparison.png` – Packet Delivery Ratio comparison
- `results/energy_remaining.png` – Remaining energy over simulation time

---

## 7. Troubleshooting

### NS-2 won't compile on Ubuntu 20.04+

Use Docker with Ubuntu 18.04:

```bash
docker pull ubuntu:18.04
docker run -it -v $(pwd):/project ubuntu:18.04 bash
# Inside container:
apt-get update && apt-get install -y gcc-4.8 g++-4.8 build-essential ...
# Then follow steps above
```

### `ns: command not found`

Make sure environment variables are set:

```bash
source ~/.bashrc
which ns    # Should print path to ns binary
```

### Compilation error: `ls.h`

Apply the sed fix from Step 3 above.

### NAM not found

```bash
sudo apt-get install nam
```

---

## Notes

- All modifications are **additive** — original NS-2 behaviour is preserved unless distance > 150 units or backoff conditions trigger.
- To restore original NS-2 behaviour, replace the modified files with the `.bak` backups and recompile.
