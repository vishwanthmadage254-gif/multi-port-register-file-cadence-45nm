# Area- and Power-Efficient Multi-Port Register File (Cadence 45nm ASIC Flow)

**Superscalar Port-Scaling Study (2R1W vs. 4R2W) & Banked Clock-Gated Optimization**  
Implemented and verified end-to-end on **Cadence Xcelium 22.09**, **Genus 21.1**, and **Innovus 21.1** using the **45nm `gsclib045`** standard-cell library.

---

## Key 45nm Measured Results (`gsclib045` `slow.lib` + Physical LEF, 100 MHz)

| Architecture | Ports | Cell Count | Total Area (µm²) | Total Power (µW) | Reg Power (µW) | Read Delay (ps) | PDP (fJ) | Clock Gating |
|---|---|---:|---:|---:|---:|---:|---:|---|
| `baseline_2r1w` | 2R1W | 538 | 2304.25 | 259.65 | 164.81 | 3050 | 791.92 | None |
| **`opt_2r1w`** *(4-Bank + ICG + Hier Read)* | 2R1W | **306** *(−43.1%)* | **1823.94** *(−20.8%)* | **163.12** *(−37.2%)* | **88.00** *(−46.6%)* | **1504** *(−50.7%)* | **245.33** *(−69.0%)* | 16 × `TLATNTSCAX2` (100% FFs) |
| `baseline_4r2w` | 4R2W | 947 | 3553.57 | 270.40 | 149.97 | 3101 | 838.52 | None |
| **`opt_4r2w`** *(2-Bank Interleaved + ICG)* | 4R2W | **702** *(−25.9%)* | **3456.11** *(−2.7% / −26.4% net)* | **255.53** *(−5.5%)* | **100.29** *(−33.1%)* | **1846** *(−40.5%)* | **471.70** *(−43.7%)* | 16 × `TLATNTSCAX2` (100% FFs) |

### Physical Signoff (`opt_4r2w` in Cadence Innovus 21.1)
- **Functional Verification (Xcelium 22.09):** `1,682 / 1,682` checks passed (`0` errors, `100%` bit-for-bit equivalence)
- **Placed & Routed Core / Die:** `59.80 × 58.14 µm` (`3476.8 µm²`, `73.7%` density) | Die: `79.80 × 78.28 µm` (`6246.7 µm²`)
- **Silicon Instances:** `1,208` total (`703` functional std cells + `505` filler cells), `749` routed nets (`0.00%` H/V overflow)
- **Timing & Verification:** `WNS = +6.799 ns` (`0` violations) | **`verifyConnectivity`: 0 errors** | **`verify_drc`: 0 DRC violations**

---

## Project Deliverables & Directory Map
- **Final Project Report (PDF):** `docs/final_report/Multi_Port_Register_File_Final_Report.pdf`
- **12-Slide Interactive Presentation:** `presentation/Multi_Port_Register_File_Presentation.html`
- **4-Chart Comparison Dashboard (PDF):** `results/comparison/45nm_Comparison_Charts.pdf`
- **10T CMOS MOSFET Bitcell Schematic (PDF/HTML):** `docs/schematics/10T_2R1W_MOSFET_Bitcell_Schematic.pdf`
- **MobaXterm & Cadence Command Guide (PDF):** `docs/Cadence_VLSI_Project_Command_Guide.pdf`
- **RTL (Verilog-2001, Cadence & Vivado 2018 compatible):** `rtl/baseline/` & `rtl/optimized/`
- **Self-Checking Testbenches:** `testbench/baseline_tb/` & `testbench/optimized_tb/`
- **SDC Timing Constraints & Cadence TCL Scripts:** `constraints/` & `cadence/{genus,innovus}/`
- **45nm Genus Reports:** `area/`, `power/`, `timing/`, `synthesis/`
