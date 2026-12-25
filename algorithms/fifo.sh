#!/bin/bash
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

title "FIFO Page Replacement"

echo "${DIM}FIFO: replaces the oldest page. Simple, but can show Belady's Anomaly.${NC}"
load_page

pageFaultCount=0
memoryIndex=0

# Initialize memory frames
for ((i=0; i<numberOfFrames; i++))
do
    memory[i]=-1
done

echo
echo "${BOLD}The Page Replacement Process is -->${NC}"

for ((i=0; i<numberOfPages; i++))
do
    found=0

    # Check whether the page is already in memory
    for ((j=0; j<numberOfFrames; j++))
    do
        if (( memory[j] == pages[i] ))
        then
            found=1
            break
        fi
    done

    # Replace page if not found
    if (( found == 0 ))
    then
        if (( memory[memoryIndex] == -1 )); then reason="There is an empty frame, so the page goes there."
        else reason="Page ${memory[memoryIndex]} came in first, so it is removed."
        fi
        memory[memoryIndex]=${pages[i]}
        ((pageFaultCount++))
        memoryIndex=$(( (memoryIndex + 1) % numberOfFrames ))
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
echo "${RED}The number of Page Faults using FIFO is: $pageFaultCount${NC}"
echo "${GREEN}Total Hits: $hits${NC}"
echo "${CYAN}Hit Ratio: $(average $((hits * 100)) $numberOfPages)%${NC}"
echo "${CYAN}Fault Ratio: $(average $((pageFaultCount * 100)) $numberOfPages)%${NC}"
result "$pageFaultCount $(average $((hits * 100)) $numberOfPages)"

