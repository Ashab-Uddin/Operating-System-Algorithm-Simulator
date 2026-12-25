#!/bin/bash
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

title "SJF CPU Scheduling"

echo "${DIM}SJF: shortest burst runs first. Low average waiting time, but long jobs may starve.${NC}"
load_cpu

#sorting according to bt
for ((i=0; i<n; i++))
do
    for ((j=i+1; j<n; j++))
    do
        if ((bt[i] > bt[j] || (bt[i] == bt[j] && p[i] > p[j])))
        then
            temp=${bt[i]}; bt[i]=${bt[j]}; bt[j]=$temp
            temp=${p[i]};  p[i]=${p[j]};   p[j]=$temp
        fi
    done
done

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
    why[i]="P${p[i]} has the smallest burst time (${bt[i]}), so it runs now."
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

