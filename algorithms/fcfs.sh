#!/bin/bash
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

title "FCFS CPU Scheduling"

echo "${DIM}FCFS: processes run in arrival order. Simple, but long jobs delay the rest.${NC}"
load_cpu

#Calculate WT and TAT
wt[0]=0
tat[0]=${bt[0]}

for ((i=1; i<n; i++))
do
    wt[i]=${tat[$((i-1))]}
    tat[i]=$((wt[i] + bt[i]))
done

#Display the result
for ((i=0; i<n; i++))
do
    seg_p[i]=${p[i]}
    seg_len[i]=${bt[i]}
    why[i]="P${p[i]} came first, so it runs now."
done

animate_cpu
gantt_chart

echo
echo "${BOLD}Process	BT	WT	TAT${NC}"

total_wt=0
total_tat=0

for ((i=0; i<n; i++))
do
    echo "$(pcolor ${p[i]})P${p[i]}	${bt[i]}	${wt[i]}	${tat[i]}${NC}"
    total_wt=$((total_wt + wt[i]))
    total_tat=$((total_tat + tat[i]))
done

echo
echo "${GREEN}Average Waiting Time = $(average $total_wt $n)${NC}"
echo "${GREEN}Average Turnaround Time = $(average $total_tat $n)${NC}"
cpu_extra

