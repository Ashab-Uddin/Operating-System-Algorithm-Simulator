#!/bin/bash
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

title "MVT (Variable Partition)"

echo "${DIM}MVT: partitions match process sizes. No internal fragmentation; free space is external.${NC}"
load_memory mvt
mp=("${process[@]}"); n=$m

# draw the whole memory as one bar
draw_memory() {
    local width=50 k start end sum=0 prev=0
    printf "  |"
    for ((k=0; k<alloc_count; k++))
    do
        sum=$((sum + mp[k]))
        end=$((sum * width / ms))
        printf "$(pcolor $((k+1)))%s${NC}" "$(repeat '█' $((end - prev)))"
        prev=$end
    done
    printf "${DIM}%s${NC}| %d/%d used\n" "$(repeat '░' $((width - prev)))" "$used_mem" "$ms"
}

echo
printf "${BOLD}%-10s%-10s%s${NC}\n" "Process" "Memory" "Allocated"

used_mem=0      # Total memory allocated so far
alloc_count=0   # Number of processes allocated

for ((i=0; i<n; i++))
do
    rem=$((ms - used_mem))
    printf "$(pcolor $((i+1)))%-10s%-10s${NC}" "P$((i+1))" "${mp[i]}"

    if ((mp[i] <= rem))
    then
        used_mem=$((used_mem + mp[i]))
        alloc_count=$((alloc_count + 1))
        echo "${GREEN}YES${NC}"
        why_line "It needs ${mp[i]} and $rem is free, so it fits."
        draw_memory
    else
        echo "${RED}NO (Memory Full)${NC}"
        why_line "It needs ${mp[i]} but only $rem is free."
        break
    fi
    pause
done

ef=$((ms - used_mem))

echo
echo "${CYAN}Total Memory Allocated: $used_mem Bytes${NC}"
echo "${YELLOW}Total External Fragmentation: $ef Bytes${NC}"
echo "${YELLOW}Internal Fragmentation: 0 Bytes${NC}"
util=$(average $((used_mem * 100)) $ms)
echo "${YELLOW}Memory Utilization: $util%${NC}"
result "$alloc_count $util 0 $ef"

