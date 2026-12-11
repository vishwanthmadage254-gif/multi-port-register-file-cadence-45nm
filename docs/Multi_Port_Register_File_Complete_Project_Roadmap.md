# Multi-Port Register File: Complete VLSI Project Development Guide

## Project working title

**Design and Implementation of an Area- and Power-Efficient Multi-Port
Register File Using Cadence Tools**

> **Project status:** This is a development plan and initial research
> direction. The final optimization technique must be selected only
> after reviewing relevant papers, checking the available Cadence
> tools/PDK, and measuring a conventional baseline. Do not claim power,
> area, or delay improvements until they are demonstrated by comparable
> simulations or implementation reports.

------------------------------------------------------------------------

# 1. Project overview

A register file is a small, fast storage structure inside a processor.
It holds operands and intermediate values that the processor needs while
executing instructions.

A multi-port register file provides multiple access ports so that more
than one read and/or write operation can occur in the same cycle. For
example, a **2-read, 1-write (2R1W)** register file can read two
independently addressed words and write one word in a clock cycle.

The cost of adding ports is an important design challenge. Additional
ports can increase:

-   Storage-cell complexity or the number of access devices.
-   Read-selection and write-selection circuitry.
-   Bitline and wordline capacitance.
-   Switching activity and dynamic power.
-   Routing congestion and physical area.
-   Read/write delay.

The project will implement a conventional multi-port register file,
establish measured baseline results, develop an optimized architecture,
and compare both designs using a consistent Cadence-based flow.

## 1.1 Initial target specification

Use this as the starting configuration. Confirm it with the project
guide or faculty before freezing the design.

  Parameter          Initial target
  ------------------ -----------------------------------------------------
  Organization       16 words × 8 bits
  Storage capacity   128 bits
  Read ports         2
  Write ports        1
  Clocking           Synchronous write
  Read behavior      Combinational/asynchronous read initially
  Write behavior     Rising-edge-triggered
  Write enable       One global write enable
  Address width      4 bits
  Data width         8 bits
  Reset              Define after confirming the intended implementation
  Technology         Use the PDK supplied by the institution
  Design flow        Cadence, exact tools to be confirmed

A 16 × 8 2R1W design is a manageable starting point. If the project
specification requires another depth, width, or port count, update the
parameters and all verification cases consistently.

## 1.2 Functional behavior

For each clock edge:

-   If `write_enable = 1`, write `write_data` into the location selected
    by `write_address`.
-   If `write_enable = 0`, do not modify the stored contents.
-   `read_data_1` continuously reflects the word selected by
    `read_address_1`.
-   `read_data_2` continuously reflects the word selected by
    `read_address_2`.
-   Both read ports operate independently.
-   Define and document read-during-write behavior when a read address
    equals the write address. For an asynchronous-read register file,
    the observed value can depend on implementation and timing; verify
    the selected behavior rather than assuming it.

If register zero is intended to be hardwired to zero, state that
explicitly and modify the write logic and verification plan. Otherwise,
all 16 locations are ordinary writable registers.

------------------------------------------------------------------------

# 2. Problem identification and motivation

## 2.1 Problem statement

As the number of read and write ports in a register file increases, the
circuitry needed to access the stored data becomes more complex.
Conventional multi-port implementations can incur additional area,
capacitance, switching activity, routing demand, and access delay. These
costs can become significant in processor datapaths where fast access
and low energy are important.

## 2.2 Project objective

Design and implement a multi-port register file and investigate
circuit/architecture-level techniques that reduce its area and/or power
while meeting the required functional and timing behavior.

## 2.3 Research question

Can an alternative read-selection, write-decoding, or switching-control
architecture reduce the measured implementation cost of a 2R1W register
file compared with a conventional implementation, without violating the
same functional and timing requirements?

## 2.4 Research gap: how to establish it properly

Do not describe "high power and area" as a new discovery. It is a known
design challenge. The research gap must be narrowed using literature
review and measured evidence.

Investigate:

1.  What architecture each reference paper uses.
2.  Which port count, word width, technology, and workload it evaluates.
3.  Whether it optimizes read paths, write paths, storage cells,
    banking, or power gating.
4.  What trade-offs it reports.
5.  Which limitation is relevant to the scope and PDK available to this
    project.

A defensible project contribution may be a carefully evaluated
implementation comparison of two or more architectures under the same
design constraints. A stronger contribution requires a specific,
justified circuit technique and evidence that it improves a metric
without unacceptable trade-offs.

## 2.5 Initial optimization candidates

Treat these as candidates to investigate, not guaranteed improvements.

  -----------------------------------------------------------------------
  Candidate               Idea                    What must be checked
  ----------------------- ----------------------- -----------------------
  Hierarchical read       Organize the read mux   Mux count, internal
  selection               as smaller selection    switching, delay,
                          stages                  layout wiring

  Shared/optimized write  Reduce duplicated       Decoder area, fanout,
  decoding                decode logic where      timing, write
                          sharing is possible     correctness

  Switching-activity      Avoid unnecessary       Activity factor, power,
  reduction               toggling in inactive    added control overhead
                          control/data paths      

  Alternative             Investigate a suitable  Cell availability,
  storage/read topology   multi-port cell or      area, read consistency,
                          replicated/banked       write coordination
                          organization            
  -----------------------------------------------------------------------

Select one main technique and, only if time permits, one secondary
technique. Avoid combining many changes at once because it becomes
difficult to attribute the measured result.

------------------------------------------------------------------------

# 3. Literature review plan

Search for papers and technical material covering:

-   Multi-ported register-file architectures.
-   Register-file read and write port implementation.
-   Banking and replication techniques.
-   Low-power memory/register-file design.
-   Multi-port SRAM/register-file circuit design.
-   Register-file design trade-offs in superscalar processors.

For every paper, record:

  Field           Information to capture
  --------------- ---------------------------------------------------
  Full citation   Authors, title, venue, year, DOI or stable URL
  Architecture    Conventional, banked, replicated, mux-based, etc.
  Configuration   Number of words, bits, and ports
  Technology      Process node or simulation technology
  Metrics         Area, power/energy, delay, frequency
  Main result     What the authors demonstrated
  Limitation      What was not addressed or what trade-off remains
  Relevance       How it informs this project

### Starting reference

Jessica H. Tseng and Krste Asanović, **"Banked Multiported Register
Files for High-Frequency Superscalar Microprocessors,"** 2003.

Use the original paper to understand banked register-file approaches and
their trade-offs. Do not transfer its reported numerical improvements to
this project; its results belong to its own processor design and
evaluation conditions.

Before finalizing the literature review, verify bibliographic details
and obtain the original papers through your institution or legitimate
public sources.

------------------------------------------------------------------------

# 4. System architecture

## 4.1 Top-level block diagram

``` text
                 +----------------------------------+
 write_address ->|                                  |
 write_data ---->|       Write Decoder / Control    |
 write_enable -->|                                  |
                 +----------------+-----------------+
                                  |
                                  v
                 +----------------------------------+
                 |                                  |
                 |       Register Storage Array     |
                 |            16 x 8                |
                 |                                  |
                 +----------------+-----------------+
                                  |
                   +--------------+--------------+
                   |                             |
                   v                             v
          +-------------------+         +-------------------+
 read_address_1 ------------->| Read Port 1 Mux   |         |
          |                   +---------+---------+         |
          |                             |                   |
          |                        read_data_1              |
          |                                                 |
 read_address_2 --------------------------------------------+
                                      |
                             +--------v----------+
                             | Read Port 2 Mux   |
                             +--------+----------+
                                      |
                                 read_data_2
```

The diagram is conceptual. The actual implementation may use separate
read-selection networks, a memory macro, a custom multi-port cell, or
another topology depending on the selected design approach and available
technology.

## 4.2 Baseline architecture

Build a conventional 16 × 8 2R1W register file first.

A simple RTL baseline can consist of:

-   A 16 × 8 storage array.
-   A 4-to-16 write decoder or equivalent write-selection logic.
-   One write-enable path.
-   Two independent 16-to-1, 8-bit read-selection networks.
-   Clocked write behavior.

The synthesized implementation may transform this RTL. Inspect the
synthesized netlist rather than assuming the tool preserves the
source-level structure.

## 4.3 Proposed architecture

After measuring the baseline and reviewing the literature:

1.  Choose one optimization candidate.
2.  Draw its block-level architecture.
3.  Explain why it could improve the selected metric.
4.  Identify its expected costs and risks.
5.  Implement it without changing the external interface.
6.  Verify that its behavior matches the baseline specification.

Keep the same register count, word width, port count, clock assumptions,
constraints, PDK, and measurement method for a fair comparison.

------------------------------------------------------------------------

# 5. Complete development roadmap

The schedule below is a suggested 10-week plan. Adjust it to the
academic calendar and lab access.

## Phase 1 --- Requirements and literature survey (Week 1)

### Tasks

-   Confirm the required register count, data width, and port count.
-   Confirm whether register zero is writable.
-   Define synchronous/asynchronous read behavior.
-   Define reset and read-during-write behavior.
-   Review multi-port register-file papers.
-   Identify the exact limitation to investigate.
-   Confirm available Cadence tools, PDK, and project deliverables.

### Deliverables

-   Requirement specification.
-   Literature review table.
-   Problem statement.
-   Research gap.
-   Initial architecture proposal.

### Exit criteria

The functional specification and evaluation conditions are agreed upon
with the project guide.

## Phase 2 --- Architecture and test planning (Week 2)

### Tasks

-   Draw the top-level block diagram.
-   Define the module interface.
-   Define the storage and read/write architecture.
-   Prepare a test plan before coding.
-   Decide how area, power, and delay will be measured.

### Deliverables

-   Block diagram.
-   Interface specification.
-   Read/write timing diagrams.
-   Verification plan.

## Phase 3 --- Conventional RTL implementation (Weeks 3--4)

### Tasks

-   Write synthesizable Verilog for the baseline.
-   Implement the storage array and write logic.
-   Implement two independent read ports.
-   Add parameter definitions where appropriate.
-   Create a self-checking testbench.
-   Simulate normal and corner-case operations.
-   Fix functional errors before synthesis.

### Deliverables

-   Baseline RTL.
-   Testbench.
-   Simulation logs and waveforms.
-   Functional verification report.

## Phase 4 --- Baseline synthesis and measurement (Week 5)

### Tasks

-   Run synthesis using the available Cadence flow.
-   Inspect the mapped netlist.
-   Record cell area and cell counts.
-   Run timing analysis with documented constraints.
-   Estimate or measure power using realistic switching activity.
-   Save tool settings, reports, and logs.

### Deliverables

-   Baseline synthesis netlist.
-   Area report.
-   Timing report.
-   Power report or clearly labelled estimate.
-   Baseline results table.

## Phase 5 --- Optimization design and implementation (Weeks 6--7)

### Tasks

-   Select the optimization based on the literature and baseline
    evidence.
-   Draw the proposed architecture.
-   Implement the optimized RTL or circuit.
-   Keep the external interface and functional specification unchanged.
-   Run the same testbench against the optimized design.
-   Debug any mismatches.
-   Synthesize with the same constraints and settings.

### Deliverables

-   Proposed architecture diagram.
-   Optimized RTL/schematic.
-   Verification results.
-   Optimized synthesis reports.

## Phase 6 --- Physical implementation and verification (Weeks 8--9)

The physical-design route depends on the available tools and project
requirements.

### If using a standard-cell RTL flow

Typical stages, where licensed and available:

1.  RTL elaboration and synthesis using Genus.
2.  Timing constraints and synthesis optimization.
3.  Floorplanning and power planning.
4.  Placement.
5.  Clock-tree synthesis if the design requires a clock tree.
6.  Routing.
7.  Parasitic extraction.
8.  Post-route timing and power analysis.
9.  DRC and LVS using the available signoff tools.

### If using a full-custom Virtuoso flow

Typical stages:

1.  Create transistor-level schematics for the required cells or blocks.
2.  Simulate with Spectre.
3.  Design layouts in Virtuoso Layout Suite.
4.  Run DRC.
5.  Run LVS.
6.  Extract parasitics if supported.
7.  Run post-layout simulation.

Do not assume every stage is required or available. Confirm the exact
flow with the lab instructor and PDK documentation.

### Deliverables

-   Physical layout or custom-cell layout, as required.
-   DRC report.
-   LVS report.
-   Extracted/post-layout results, if available.
-   Final timing and power results.

## Phase 7 --- Comparison and documentation (Week 10)

### Tasks

-   Compare baseline and proposed designs.
-   Explain improvements and trade-offs.
-   Generate graphs and tables.
-   Document the design methodology.
-   Prepare the final report and presentation.
-   Archive RTL, testbenches, constraints, scripts, and tool reports.

### Deliverables

-   Final comparison.
-   Final report.
-   Presentation.
-   Reproducible project folder.

------------------------------------------------------------------------

# 6. Cadence tool flow

The exact toolset must be confirmed with the institution. Cadence
product availability and licensing vary between labs.

  -----------------------------------------------------------------------
  Task                    Possible Cadence tool   Purpose
  ----------------------- ----------------------- -----------------------
  RTL synthesis           Genus                   Elaborate, synthesize,
                                                  and map RTL

  Schematic capture       Virtuoso Schematic      Draw transistor-level
                          Editor                  circuits

  Circuit simulation      Spectre / ADE           Simulate
                                                  transistor-level
                                                  designs

  Custom layout           Virtuoso Layout Suite   Create custom IC layout

  Place and route         Innovus                 Physical implementation
                                                  of synthesized logic

  Static timing analysis  Tempus                  Timing analysis

  Physical verification   Pegasus or PVS, if      DRC/LVS and related
                          available               checks
  -----------------------------------------------------------------------

### Important distinction

There are two possible implementation routes:

**Route A --- RTL-to-layout:** Verilog → Genus synthesis → Innovus
physical implementation → timing/power/physical verification.

**Route B --- Full-custom circuit design:** Virtuoso schematic → Spectre
simulation → Virtuoso layout → DRC/LVS → extracted simulation.

A mixed flow is possible, but do not mix tool stages without a clear
methodology. A register file implemented as standard-cell RTL is not the
same as a custom transistor-level register-file array.

------------------------------------------------------------------------

# 7. RTL interface proposal

A suggested interface for the 16 × 8, 2R1W baseline:

``` verilog
module multiport_register_file (
    input  wire       clk,
    input  wire       write_enable,
    input  wire [3:0] write_address,
    input  wire [7:0] write_data,
    input  wire [3:0] read_address_1,
    input  wire [3:0] read_address_2,
    output wire [7:0] read_data_1,
    output wire [7:0] read_data_2
);
```

This is an interface proposal, not a complete implementation. Confirm
reset, initialization, register-zero, and read-during-write requirements
before finalizing the RTL.

### RTL coding rules

-   Use synthesizable constructs.
-   Use nonblocking assignments in clocked sequential logic.
-   Avoid unintended latches.
-   Keep combinational read logic complete.
-   Avoid simulation-only constructs in synthesizable modules.
-   Make the intended behavior explicit in comments and documentation.

------------------------------------------------------------------------

# 8. Functional verification plan

A self-checking testbench should compare the design outputs with a
software reference model.

## 8.1 Required test cases

  -----------------------------------------------------------------------
  Test                                Expected result
  ----------------------------------- -----------------------------------
  Write each register                 Correct location stores the input
                                      word

  Read each register on port 1        Port 1 returns the selected word

  Read each register on port 2        Port 2 returns the selected word

  Read two different addresses        Both ports return the correct
                                      independent values

  Read the same address on both ports Both ports return the same stored
                                      word

  Write disabled                      No register changes

  Repeated writes to one address      Latest permitted write is stored

  Read and write different addresses  Read returns the selected
                                      unaffected word

  Read and write same address         Matches the documented
                                      read-during-write behavior

  Boundary addresses                  Addresses 0 and 15 work correctly

  Random operations                   Output matches the reference model
  -----------------------------------------------------------------------

## 8.2 Verification acceptance criteria

-   All directed tests pass.
-   Randomized tests pass for a documented number of cycles.
-   No unexpected X/Z values occur after the design has been initialized
    according to the chosen methodology.
-   Both read ports operate independently.
-   The optimized design matches the baseline functional specification.

Store the simulation seed and test logs so that failures can be
reproduced.

------------------------------------------------------------------------

# 9. Performance evaluation methodology

The comparison is only meaningful when both designs use the same
conditions.

## 9.1 Metrics

  -----------------------------------------------------------------------
  Metric                              Meaning
  ----------------------------------- -----------------------------------
  Cell area                           Sum of mapped standard-cell area

  Layout/core area                    Physical area, reported separately
                                      from cell area

  Dynamic power                       Switching-related power under a
                                      specified activity pattern

  Leakage power                       Static leakage under stated
                                      conditions

  Read delay                          Input/address-to-read-output delay
                                      under a defined timing condition

  Write timing                        Relevant setup, hold, and
                                      clock-to-Q behavior

  Maximum frequency                   Derived from the actual critical
                                      path and constraints

  Power-delay product                 Power × delay, with units stated
  -----------------------------------------------------------------------

Do not compare a synthesis-only area number with a post-route area
number as though they were measured at the same stage. Label every
result by implementation stage.

## 9.2 Percentage improvement

For a metric where lower is better:

\[ `\text{Improvement (\%)}`{=tex} =
`\frac{\text{Baseline} - \text{Proposed}}`{=tex}
{`\text{Baseline}`{=tex}} `\times 100`{=tex} \]

For example, calculate area improvement using the same area definition
for both designs. Use the same approach for power and delay.

## 9.3 Power measurement requirements

Power depends on switching activity, clock frequency, voltage, process
corner, and workload.

Document:

-   Supply voltage.
-   Clock frequency.
-   Process and temperature corner.
-   Input stimulus/workload.
-   Switching activity source (for example, simulation activity).
-   Whether the result is pre-layout or post-layout.
-   Whether clock, internal, switching, and leakage components are
    included.

A power estimate without documented activity and operating conditions is
not sufficient evidence for a low-power claim.

## 9.4 Fair comparison checklist

-   Same PDK and process corner.
-   Same supply voltage and temperature.
-   Same clock and timing constraints.
-   Same register count, word width, and port count.
-   Same functional behavior.
-   Same synthesis and physical-design settings where possible.
-   Same input activity/workload.
-   Same reporting stage.
-   Same definitions for area, delay, and power.

------------------------------------------------------------------------

# 10. Risks and design decisions

  -----------------------------------------------------------------------
  Risk or uncertainty                 Action
  ----------------------------------- -----------------------------------
  Cadence tool access is limited      Confirm licenses and lab setup
                                      before choosing the implementation
                                      route

  PDK is not available                Ask the lab for the approved PDK;
                                      do not select a process node
                                      arbitrarily

  RTL infers an unexpected memory or  Inspect synthesis reports and
  mux structure                       mapped netlist

  Proposed technique increases delay  Measure the trade-off and revise
                                      the architecture

  Power reports are unavailable       Report the available proxy
                                      honestly; do not label it measured
                                      power

  Custom multi-port cells are         Use a standard-cell implementation
  unavailable                         or an explicitly justified custom
                                      design

  Project scope becomes too large     Keep 16 × 8, 2R1W as the minimum
                                      working target

  Literature result is not            Treat published results as context,
  reproducible                        not as a guaranteed target
  -----------------------------------------------------------------------

------------------------------------------------------------------------

# 11. Suggested project folder structure

``` text
multi_port_register_file/
|
+-- docs/
|   +-- problem_statement.md
|   +-- literature_review.md
|   +-- architecture.md
|   +-- verification_plan.md
|   +-- final_report/
|
+-- rtl/
|   +-- baseline/
|   +-- optimized/
|
+-- testbench/
|   +-- baseline_tb/
|   +-- optimized_tb/
|   +-- reference_model/
|
+-- constraints/
|   +-- timing_constraints/
|
+-- cadence/
|   +-- genus/
|   +-- virtuoso/
|   +-- spectre/
|   +-- innovus/
|   +-- tempus/
|   +-- physical_verification/
|
+-- results/
|   +-- baseline/
|   +-- optimized/
|   +-- comparison/
|
+-- reports/
|   +-- synthesis/
|   +-- timing/
|   +-- power/
|   +-- area/
|   +-- drc_lvs/
|
+-- presentation/
|
+-- README.md
```

Use version control for RTL, testbenches, constraints, scripts, and
documentation. Do not commit licensed PDK files or restricted Cadence
installation files.

------------------------------------------------------------------------

# 12. Final project report structure

1.  Abstract
2.  Introduction
3.  Background on register files
4.  Existing problem and motivation
5.  Literature review
6.  Research gap and project objectives
7.  Conventional architecture
8.  Proposed optimized architecture
9.  RTL or transistor-level implementation methodology
10. Cadence design and verification flow
11. Functional verification results
12. Synthesis and physical implementation results
13. Area, power, and delay comparison
14. Discussion of trade-offs and limitations
15. Conclusion and future scope
16. References
17. Appendix: RTL, testbench, constraints, and supplementary reports

------------------------------------------------------------------------

# 13. Information to confirm before implementation

Do not freeze the design until these questions are answered:

-   [ ] Which Cadence tools are installed and licensed?
-   [ ] Is the project RTL-based, transistor-level, or both?
-   [ ] Which PDK/process node is available?
-   [ ] Is standard-cell synthesis expected?
-   [ ] Is custom layout required?
-   [ ] Is post-layout simulation required?
-   [ ] What register count and data width does the faculty expect?
-   [ ] Is 2R1W the required port configuration?
-   [ ] Is register zero writable?
-   [ ] What reset and read-during-write behavior is expected?
-   [ ] Which performance metric is the primary project target?
-   [ ] What are the submission date and evaluation criteria?

------------------------------------------------------------------------

# 14. Immediate next steps

Complete these in order:

1.  Obtain the exact project requirements from the faculty.
2.  Confirm Cadence tools, licenses, and PDK with the lab.
3.  Finalize the 16 × 8, 2R1W functional specification (or revise it if
    required).
4.  Read and summarize the key multi-port register-file papers.
5.  Implement and verify the conventional baseline.
6.  Measure the baseline before selecting the final optimization.
7.  Implement one justified optimization.
8.  Run the same verification and measurement flow on both designs.
9.  Compare results and document trade-offs.
10. Complete physical verification and the final report.

## Definition of project completion

The project is complete when:

-   The functional specification is documented.
-   The conventional baseline is implemented and verified.
-   The proposed architecture has a clearly explained rationale.
-   Both designs pass equivalent functional tests.
-   Cadence results are collected under documented, comparable
    conditions.
-   The claimed improvement is supported by measured results.
-   Required physical checks (such as DRC/LVS) are completed if custom
    layout is part of the assignment.
-   RTL, testbenches, constraints, reports, and documentation are
    organized and reproducible.

**Core principle:** First build a correct baseline. Then optimize one
clearly identified limitation. Finally, prove the result through a fair
Cadence-based comparison.
