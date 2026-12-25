#!/bin/bash
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

title "Best Fit Memory Allocation"

echo "${DIM}Best Fit: uses the smallest block that fits. Less waste, but searches every block.${NC}"
load_memory fit
for ((i=0; i<n; i++)); do allocated[i]=0; used[i]=0; done

total_if=0

# Best Fit Allocation
for ((i=0; i<m; i++))
do
    best=-1
    echo
    echo "${BOLD}$(pcolor $((i+1)))Allocating P$((i+1)) (size ${process[i]})${NC}"
    pause

    for ((j=0; j<n; j++))
    do
        if ((allocated[j] == 0 && block[j] >= process[i]))
        then
            if ((best == -1 || block[j] < block[best]))
            then
                best=$j
            fi
        fi
    done

    if ((best != -1))
    then
        allocated[best]=$((i+1))
        used[best]=${process[i]}
        remaining[i]=$((block[best] - process[i]))
        chosen_block[i]="B$((best + 1))"
        total_if=$((total_if + remaining[i]))
        why_line "B$((best + 1)) (${block[best]}) is the smallest free block that is big enough."
        echo "  ${GREEN}✔ P$((i+1)) -> B$((best + 1))${NC}"
    else
        chosen_block[i]="None"
        remaining[i]="Not Allocated"
        echo "  ${RED}✘ P$((i+1)) Not Allocated${NC}"
        why_line "No free block is big enough for ${process[i]}."
    fi

    for ((j=0; j<n; j++))
    do
        draw_block $((j+1)) ${block[j]} ${used[j]} ${allocated[j]}
    done
    pause
done

title "Allocation Result"
printf "${BOLD}%-10s%-10s%-10s%s${NC}\n" "Process" "Size" "Block" "Remaining Space"

for ((i=0; i<m; i++))
do
    printf "$(pcolor $((i+1)))%-10s%-10s%-10s%s${NC}\n" "P$((i+1))" "${process[i]}" "${chosen_block[i]}" "${remaining[i]}"
done

echo
echo "${YELLOW}Total Internal Fragmentation: $total_if${NC}"
placed=0; inuse=0; total=0
for ((j=0; j<n; j++))
do
    total=$((total + block[j])); inuse=$((inuse + used[j]))
    (( allocated[j] > 0 )) && ((placed++))
done
util=$(average $((inuse * 100)) $total)
echo "${YELLOW}Memory Utilization: $util%   Free memory: $((total - inuse))${NC}"
result "$placed $util $total_if"

