#!/bin/bash
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

title "LRU Page Replacement"

echo "${DIM}LRU: replaces the least recently used page. Effective, but needs usage tracking.${NC}"
load_page

pageFaultCount=0
timeCounter=0

# Initialize memory frames and last-used timestamps
for ((i=0; i<numberOfFrames; i++))
do
    memory[i]=-1
    lastUsed[i]=0
done

echo
echo "${BOLD}The Page Replacement Process is -->${NC}"

for ((i=0; i<numberOfPages; i++))
do
    found=0
    ((timeCounter++))

    # Check whether the page is already in memory
    for ((j=0; j<numberOfFrames; j++))
    do
        if (( memory[j] == pages[i] ))
        then
            found=1
            lastUsed[j]=$timeCounter
            break
        fi
    done

    # Replace LRU page if not found
    if (( found == 0 ))
    then
        lruIndex=0
        for ((j=1; j<numberOfFrames; j++))
        do
            if (( lastUsed[j] < lastUsed[lruIndex] ))
            then
                lruIndex=$j
            fi
        done

        if (( memory[lruIndex] == -1 )); then reason="There is an empty frame, so the page goes there."
        else reason="Page ${memory[lruIndex]} was not used for the longest time, so it is removed."
        fi

        memory[lruIndex]=${pages[i]}
        lastUsed[lruIndex]=$timeCounter
        ((pageFaultCount++))
    fi

    # Display memory frames
    if (( found == 0 )); then draw_frames fault; else draw_frames hit; fi

    if (( found == 0 ))
    then
        printf "  ${RED}Page Fault No: %d${NC}" "$pageFaultCount"
    else
        printf "  ${GREEN}Hit${NC}"
    fi

    echo
    if (( found == 0 )); then why_line "$reason"; else why_line "The page is already in memory, so nothing changes."; fi
    pause
done

hits=$((numberOfPages - pageFaultCount))
echo
echo "${RED}The number of Page Faults using LRU is: $pageFaultCount${NC}"
echo "${GREEN}Total Hits: $hits${NC}"
echo "${CYAN}Hit Ratio: $(average $((hits * 100)) $numberOfPages)%${NC}"
echo "${CYAN}Fault Ratio: $(average $((pageFaultCount * 100)) $numberOfPages)%${NC}"
result "$pageFaultCount $(average $((hits * 100)) $numberOfPages)"

