#!/bin/bash
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

title "MFT (Fixed Partition)"

echo "${DIM}MFT: memory is split into equal fixed partitions. Simple, but causes internal fragmentation.${NC}"
load_memory mft
mp=("${process[@]}"); n=$m

nob=$((ms / bs))
ef=$((ms - nob * bs))

echo
echo "${CYAN}No. of Blocks available in memory: $nob${NC}"
echo
printf "${BOLD}PROCESS\tREQUIRED\tALLOCATED\tINTERNAL FRAGMENTATION${NC}\n"

tif=0
p=0

for ((i=0; i<n && p<nob; i++))
do
    printf "$(pcolor $((i+1)))P%d${NC}\t%d\t\t" "$((i+1))" "${mp[i]}"

    if (( mp[i] > bs ))
    then
        printf "${DIM}(too big for a $bs block)${NC} "
        printf "${RED}NO${NC}\t\t---\n"
    else
        printf "${GREEN}YES${NC}\t\t%d\n" "$((bs - mp[i]))"
        tif=$((tif + bs - mp[i]))
        owner[p]=$((i+1))
        p=$((p + 1))
    fi
    pause
done

if (( i < n ))
then
    echo
    echo "${RED}Memory is Full, Remaining Processes cannot be accommodated.${NC}"
fi

echo
echo "${BOLD}Memory Map:${NC}"
show=$nob
(( show > 20 )) && show=20
for ((j=0; j<show; j++))
do
    k=${owner[j]:-0}
    u=0
    (( k > 0 )) && u=${mp[$((k-1))]}
    draw_block $((j+1)) $bs $u $k
done
(( nob > show )) && echo "  ... $((nob - show)) more blocks"

echo
echo "${YELLOW}Total Internal Fragmentation is: $tif Bytes${NC}"
echo "${YELLOW}Total External Fragmentation is: $ef Bytes${NC}"
inuse=0
for k in "${owner[@]}"; do inuse=$((inuse + mp[k-1])); done
util=$(average $((inuse * 100)) $ms)
echo "${YELLOW}Memory Utilization: $util%   Free memory: $((ms - inuse))${NC}"
result "$p $util $tif $ef"

