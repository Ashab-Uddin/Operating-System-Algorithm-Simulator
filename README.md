# OS Algorithm Simulator

A menu-driven **Bash** application that simulates CPU scheduling, memory management and page replacement algorithms in the terminal, with coloured, step-by-step output.

![Bash](https://img.shields.io/badge/Bash-4.3%2B-4EAA25?logo=gnubash&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Linux-blue)

**Course:** CSE 402, Operating System Lab (Section 232_D6, Fall 2026)  
**Course Teacher:** Sanjida Akter  
**Institution:** Department of CSE, Green University of Bangladesh

## Table of Contents

1. [Overview](#overview)
   - [Algorithms](#algorithms)
   - [Features](#features)
2. [Getting Started](#getting-started)
   - [Requirements](#requirements)
   - [Run the Simulator](#run-the-simulator)
3. [Usage](#usage)
   - [Menu Steps](#menu-steps)
   - [Input Files](#input-files)
   - [Input Limits](#input-limits)
4. [Sample Results](#sample-results)
5. [Project Structure](#project-structure)
6. [Limitations and Future Work](#limitations-and-future-work)
7. [Authors](#authors)

---

## Overview

### Algorithms

| Category | Algorithms | Metrics |
|---|---|---|
| CPU Scheduling | FCFS, SJF (non-preemptive), Priority (non-preemptive), Round Robin | Waiting, turnaround and response time |
| Memory Management | First Fit, Best Fit, Worst Fit, MFT, MVT | Allocation, utilisation, fragmentation |
| Page Replacement | FIFO, LRU | Page faults, hits, hit and fault ratio |

> In Priority scheduling, **a lower number means a higher priority**.

### Features

**Input**
- Manual or file input, with a preview and edit option before running
- Input validation with clear error messages

**Output**
- Gantt charts, memory block diagrams and page frame views
- A reason shown for each decision
- Compare mode with bar charts that highlight the best result

**Controls**
- Adjustable animation speed and step-by-step mode
- Option to save results to `report.txt`

---

## Getting Started

### Requirements

- Linux (or WSL on Windows)
- Bash 4.3 or newer (check with `bash --version`)
- Standard tools: `awk`, `grep`, `sed`, `tr`, `sort`
- A terminal with ANSI colour and UTF-8 support

### Run the Simulator

Open a terminal in the project folder and run:

```bash
bash simulator.sh
```

Or make the script executable first:

```bash
chmod +x simulator.sh
./simulator.sh
```

---

## Usage

### Menu Steps

1. Choose a category from the main menu:

   ```text
   1) CPU Scheduling
   2) Memory Management
   3) Page Replacement
   4) Settings
   0) Exit
   ```

2. Choose an algorithm or a compare option.
3. Select **Manual** or **File** input.
4. Check the preview, then **Run**, **Edit** or go **Back**.
5. After a single algorithm or comparison run, type `y` to append the result to `report.txt`.

Press `Ctrl+C` in a menu to exit.

### Input Files

Edit the files in `data/` to use your own values. Separate list items with spaces.

**`data/cpu.txt`**

```text
burst=24 3 3
priority=3 1 2
quantum=4
```

**`data/memory.txt`**

```text
block=100 500 200 300 600
process=212 417 112 426
total=1000
partition=300
```

**`data/page.txt`**

```text
pages=1 2 3 4 1 2 5 1 2 3 4 5
frames=3
```

### Input Limits

| Value | Allowed range |
|---|---|
| Number of CPU processes | 1 to 20 |
| Burst time, time quantum | 1 to 1000 |
| Priority | 0 to 1000 |
| Number of memory blocks or memory processes | 1 to 20 |
| Memory sizes | 1 to 1000000 |
| Page references | 1 to 50 values, each 0 to 999 |
| Frames | 1 to 10 |

---

## Sample Results

Results for the sample data above.

### CPU Scheduling

| Algorithm | Avg. Waiting | Avg. Turnaround | Avg. Response |
|---|---|---|---|
| FCFS | 17.00 | 27.00 | 17.00 |
| SJF | 3.00 | 13.00 | 3.00 |
| Priority | 3.00 | 13.00 | 3.00 |
| Round Robin | 5.67 | 15.67 | 3.67 |

### Memory Management

| Technique | Allocated | Utilisation |
|---|---|---|
| First Fit | 3 of 4 | 43.59% |
| Best Fit | 4 of 4 | 68.65% |
| Worst Fit | 3 of 4 | 43.59% |
| MFT | 2 of 4 | 32.40% |
| MVT | 3 of 4 | 74.10% |

> The fit algorithms use the block list, while MFT and MVT use the total memory, so compare the two groups separately.

### Page Replacement

| Algorithm | Faults (3 frames) | Faults (4 frames) |
|---|---|---|
| FIFO | 9 | 10 |
| LRU | 10 | 8 |

> FIFO has more faults with more frames here. This is known as **Belady's Anomaly**.

---

## Project Structure

```text
.
├── simulator.sh          # Main menu and settings
├── algorithms/
│   ├── fcfs.sh
│   ├── sjf.sh
│   ├── priority.sh
│   ├── roundrobin.sh
│   ├── first_fit.sh
│   ├── best_fit.sh
│   ├── worst_fit.sh
│   ├── mft.sh
│   ├── mvt.sh
│   ├── fifo.sh
│   ├── LRU.sh
│   └── compare.sh        # Compare mode
├── lib/
│   ├── common.sh         # Shared display and helper functions
│   └── input.sh          # Input, validation and preview
└── data/
    ├── cpu.txt
    ├── memory.txt
    └── page.txt
```

---

## Limitations and Future Work

| Current limitation | Planned improvement |
|---|---|
| All processes are assumed to arrive at time 0 | Add arrival time |
| No preemptive SJF or preemptive Priority | Add preemptive scheduling |
| No LFU or Optimal page replacement | Add LFU and Optimal |
| No memory compaction | Add compaction for MVT |

**Other limitations**
- Context switching time is ignored.
- Each memory block holds only one process in the fit algorithms.

**Other planned features**
- Disk scheduling, deadlock detection and semaphore simulation

---

## Authors

| Name |
|---|
| Ashab Uddin |
| Rukonuzzaman Topu |
