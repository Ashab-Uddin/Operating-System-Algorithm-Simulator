#!/bin/bash
# OS Algorithm Simulator - Main Menu

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/lib/common.sh"
export DELAY

export STEP=0
unset SRC QUIET
trap 'echo; echo "${CYAN}Bye!${NC}"; exit 0' INT

# run script [mode], then offer to save the report
run_algo() {
    local ok
    trap ':' INT
    bash "$DIR/algorithms/$1.sh" $2
    ok=$?
    trap 'echo; echo "${CYAN}Bye!${NC}"; exit 0' INT
    (( ok == 3 )) && return    # Back from preview
    echo
    if (( ok == 0 ))
    then
        read -r -p "Save to report.txt? (y/n): " ans
        if [[ $ans == [yY] ]]
        then
            { echo "----- $(date '+%d-%m-%Y %H:%M') -----"
              SRC=4 DELAY=0 STEP=0 bash "$DIR/algorithms/$1.sh" $2 </dev/null | sed $'s/\e\\[[0-9;]*m//g'
            } >> "$DIR/report.txt"
            echo "${GREEN}Saved: report.txt${NC}"
        fi
    fi
    read -r -p "Press Enter to continue..." _
}

# submenu "title" color "label:script[:mode]" ...
submenu() {
    local head=$1 c=$2 i label file mode
    shift 2
    local items=("$@")
    while true
    do
        [[ -t 1 ]] && clear
        echo "${c}${BOLD}===== $head =====${NC}"
        for ((i=0; i<${#items[@]}; i++))
        do
            IFS=: read -r label file mode <<< "${items[i]}"
            if [[ $file == compare ]]; then echo "${CYAN}  $((i+1))) $label${NC}"
            else echo "${c}  $((i+1))) $label${NC}"
            fi
        done
        echo "${RED}  0) Back${NC}"
        read_num "Enter your choice: " 0 ${#items[@]}
        (( value == 0 )) && return
        IFS=: read -r label file mode <<< "${items[value-1]}"
        run_algo $file $mode
    done
}

settings() {
    local speed
    while true
    do
        [[ -t 1 ]] && clear
        case $DELAY in 0.8) speed=Slow ;; 0.1) speed=Fast ;; 0) speed=Off ;; *) speed=Normal ;; esac
        echo "${CYAN}${BOLD}===== Settings =====${NC}"
        echo "${YELLOW}  1) Animation Speed: $speed${NC}"
        echo "${GREEN}  2) Step-by-step: $( ((STEP)) && echo ON || echo OFF )${NC}"
        echo "${RED}  0) Back${NC}"
        read_num "Enter your choice: " 0 2
        case $value in
            0) return ;;
            1) [[ -t 1 ]] && clear
               echo "${CYAN}${BOLD}===== Animation Speed =====${NC}"
               printf '%s\n' "  1) Slow" "  2) Normal" "  3) Fast" "  4) No animation"
               read_num "Choose speed: " 1 4
               speeds=(0.8 0.3 0.1 0); DELAY=${speeds[value-1]} ;;
            2) STEP=$((1 - STEP)) ;;
        esac
    done
}

while true
do
    [[ -t 1 ]] && clear
    echo "${BOLD}${CYAN}╔══════════════════════════════════════╗"
    echo "║        OS ALGORITHM SIMULATOR        ║"
    echo "╚══════════════════════════════════════╝${NC}"
    echo "${YELLOW}  1) CPU Scheduling${NC}"
    echo "${GREEN}  2) Memory Management${NC}"
    echo "${MAGENTA}  3) Page Replacement${NC}"
    echo "${CYAN}  4) Settings${NC}"
    echo "${RED}  0) Exit${NC}"
    read_num "Enter your choice: " 0 4
    case $value in
        0) echo "${CYAN}Bye!${NC}"; break ;;
        1) submenu "CPU Scheduling" "$YELLOW" FCFS:fcfs SJF:sjf Priority:priority "Round Robin:roundrobin" "Compare All (VS):compare:cpu" ;;
        2) submenu "Memory Management" "$GREEN" "First Fit:first_fit" "Best Fit:best_fit" "Worst Fit:worst_fit" MFT:mft MVT:mvt "Compare Fit (VS):compare:fit" "Compare MFT vs MVT:compare:mft" ;;
        3) submenu "Page Replacement" "$MAGENTA" FIFO:fifo LRU:LRU "FIFO vs LRU:compare:page" ;;
        4) settings ;;
    esac
done
