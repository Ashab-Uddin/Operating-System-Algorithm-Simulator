#!/bin/bash
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

title "Priority CPU Scheduling"

echo "${DIM}Priority: a lower number means higher priority. Low-priority jobs may starve.${NC}"
load_cpu prio

#sort the prio & bt & p
for ((i=0; i<n; i++))
do
    for ((j=i+1; j<n; j++))
    do
        if ((prio[i] > prio[j] || (prio[i] == prio[j] && p[i] > p[j])))
        then
            temp=${prio[i]}; prio[i]=${prio[j]}; prio[j]=$temp
            temp=${bt[i]};   bt[i]=${bt[j]};     bt[j]=$temp
            temp=${p[i]};    p[i]=${p[j]};       p[j]=$temp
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
    why[i]="P${p[i]} has the highest priority (${prio[i]}), so it runs now."
done

animate_cpu
gantt_chart

echo
echo "${BOLD}Process	BT	Priority	WT	TAT${NC}"

total_wt=0
total_tat=0

for ((i=0; i<n; i++))
do
    echo "$(pcolor ${p[i]})P${p[i]}	${bt[i]}	${prio[i]}		${wt[i]}	${tat[i]}${NC}"
    total_wt=$((total_wt + wt[i]))
    total_tat=$((total_tat + tat[i]))
done

echo
echo "${GREEN}Average Waiting Time = $(average $total_wt $n)${NC}"
echo "${GREEN}Average Turnaround Time = $(average $total_tat $n)${NC}"
cpu_extra

