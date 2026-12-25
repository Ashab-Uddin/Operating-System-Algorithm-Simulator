#!/bin/bash
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

title "Round Robin CPU Scheduling"

echo "${DIM}Round Robin: each process gets one time quantum per turn. Fair, but a small quantum adds context switches.${NC}"
load_cpu tq
rt=("${bt[@]}")

time=0
s=0

# Round Robin execution
while true
do
    done_flag=1

    for ((i=0; i<n; i++))
    do
        if (( rt[i] > 0 ))
        then
            done_flag=0
            seg_p[s]=$((i+1))
            why[s]="It is P$((i+1))'s turn. Time left: ${rt[i]}, quantum: $tq."

            if (( rt[i] > tq ))
            then
                seg_len[s]=$tq
                time=$((time + tq))
                rt[i]=$((rt[i] - tq))
            else
                seg_len[s]=${rt[i]}
                time=$((time + rt[i]))
                wt[i]=$((time - bt[i]))
                rt[i]=0
            fi
            ((s++))
        fi
    done

    if (( done_flag == 1 ))
    then
        break
    fi
done

animate_cpu
gantt_chart

echo
echo "${BOLD}Process	BT	WT	TAT${NC}"

total_wt=0
total_tat=0

for ((i=0; i<n; i++))
do
    tat[i]=$((bt[i] + wt[i]))
    echo "$(pcolor $((i+1)))P$((i+1))	${bt[i]}	${wt[i]}	${tat[i]}${NC}"
    total_wt=$((total_wt + wt[i]))
    total_tat=$((total_tat + tat[i]))
done

echo
echo "${GREEN}Average Waiting Time = $(average $total_wt $n)${NC}"
echo "${GREEN}Average Turnaround Time = $(average $total_tat $n)${NC}"
cpu_extra

