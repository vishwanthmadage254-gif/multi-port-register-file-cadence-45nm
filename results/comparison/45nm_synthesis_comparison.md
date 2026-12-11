# 45nm Cadence Genus Synthesis Comparison Report

**Technology:** Cadence `gsclib045` (45nm), `slow.lib` corner (1.08 V, 125 °C) + `gsclib045` Physical LEF  
**Clock Constraint:** 100 MHz (`period = 10.0 ns`, `uncertainty = 0.2 ns`, `I/O delay = 1.0 ns`, `load = 50 fF`)  
**Storage Configuration:** 16 words × 8 bits (128 bits), all 16 registers writable, synchronous active-low reset  
**Functional Verification:** Cadence Xcelium 22.09 — 100% PASS (0 errors across 532 checks for 2R1W and 624 checks for 4R2W)

---

## 1. Master 4-Architecture Comparison Table

| Architecture | Ports | Cell Count | Cell Area (µm²) | Net Area (µm²) | **Total Area (µm²)** | **Total Power (µW)** | Reg Power (µW) | **Read Delay (ps)** | **PDP (fJ)** | Clock Gating |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| `baseline_2r1w` (Conventional) | 2R1W | 538 | 1534.55 | 769.70 | **2304.25** | **259.65** | 164.81 | **3050** | **791.92** | None |
| `opt_2r1w` (4-Bank + ICG + Hier Read) | 2R1W | **306** | **1412.12** | **411.82** | **1823.94** | **163.12** | **88.00** | **1504** | **245.33** | 16 ICG (100% FFs, 48.4% toggle save) |
| `baseline_4r2w` (Conventional) | 4R2W | 947 | 2154.94 | 1398.62 | **3553.57** | **270.40** | 149.97 | **3101** | **838.52** | None |
| `opt_4r2w` (2-Bank + ICG + Hier Read) | 4R2W | **702** | 2427.17 | **1028.94** | **3456.11** | **255.53** | **100.29** | **1846** | **471.70** | 16 ICG (100% FFs, 46.9% toggle save) |

---

## 2. Percentage Improvements (Lower Is Better)

### A. 2R1W Optimization (`opt_2r1w` vs. `baseline_2r1w`)
- **Cell Count:** **−43.1%** (`538 → 306` cells)
- **Total Area:** **−20.8%** (`2304.25 → 1823.94 µm²`; Net Area **−46.5%**)
- **Total Power:** **−37.2%** (`259.65 → 163.12 µW`; Register Power **−46.6%**)
- **Critical Read Delay:** **−50.7%** (`3050 → 1504 ps`, **2.03× faster**)
- **Power-Delay Product (PDP):** **−69.0%** (`791.92 → 245.33 fJ`, **3.23× better**)

### B. 4R2W Superscalar Optimization (`opt_4r2w` vs. `baseline_4r2w`)
- **Cell Count:** **−25.9%** (`947 → 702` cells)
- **Total Area:** **−2.7%** (`3553.57 → 3456.11 µm²`; Net/Wiring Area **−26.4%**)
- **Total Power:** **−5.5%** (`270.40 → 255.53 µW`; Register Power **−33.1%**)
- **Critical Read Delay:** **−40.5%** (`3101 → 1846 ps`, **1.68× faster**)
- **Power-Delay Product (PDP):** **−43.7%** (`838.52 → 471.70 fJ`, **1.78× better**)

---

## 3. Key Engineering Takeaways for Superscalar Processor Design
1. **Why Adding Ports Is Expensive:** Scaling a conventional flat register file from 2R1W to 4R2W increases total area by **+54.2%**, cell count by **+76.0%**, and net/routing area by **+81.7%**.
2. **Why Banking + Clock Gating Wins:** Partitioning the storage array into banks with per-bank write enables allows Cadence Genus to gate **100% of the 128 flip-flops** with 16 Integrated Clock Gating (ICG) cells (cutting register power by 33–47%) while replacing deep flat 16-to-1 read mux chains with shallow hierarchical mux trees (cutting read delay by 40–51%).
3. **Design Trade-off (Honest Analysis):** In `opt_4r2w`, standard-cell area rises slightly (+12.6%) due to the 16 ICG cells and bank-selection muxes, but wiring/net area drops by **26.4%**—yielding a net total area reduction alongside a **40.5% speedup** and **43.7% better PDP**.
4. **Which Configuration Is Best?**
   - **Single-issue / low-power embedded core:** **`opt_2r1w`** (lowest area `1824 µm²`, lowest power `163 µW`, fastest `1.50 ns`).
   - **2-issue superscalar core:** **`opt_4r2w`** (delivers **2× read/write throughput** while actually running **39.5% faster** and using **less total power** than the conventional 2R1W!).

---

## 4. Physical Implementation & Signoff Results (Cadence Innovus 21.1, 45nm `gsclib045`)

**Target Design:** `opt_4r2w` (`multiport_register_file_4r2w_opt` — Optimized 2-Bank Interleaved Superscalar 4R2W)

| Physical Signoff Metric | Measured Value | Status |
|---|---|---|
| Design Status | Fully Placed & Routed (`M1`–`M10`) | PASS |
| Functional Standard Cells | `703` (`128 × DFFHQX1`, `16 × TLATNTSCAX2` ICG, `128 × MX4XL`, `128 × MXI2XL`, etc.) | Verified |
| Total Silicon Instances (incl. Fillers) | `1,208` | Complete |
| Core Area (Utilization) | `59.80 µm × 58.14 µm = 3476.8 µm²` (`73.7%` density) | Clean |
| Total Die Area (incl. Power Rings) | `79.80 µm × 78.28 µm = 6246.7 µm²` | Clean |
| Total Routed Nets | `749` nets (`0.00%` H/V routing overflow) | Clean |
| Post-Placement Setup Timing (`WNS`) | `+6.799 ns` (`0` violating paths, `0` DRV violations) | MET |
| **`verifyConnectivity`** | **0 problems, 0 warnings** | **PASS** |
| **`verify_drc`** | **0 DRC violations** | **PASS** |
