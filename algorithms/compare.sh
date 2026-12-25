#!/bin/bash
# Compare Mode: cpu | fit | mft | page
A="$(dirname "${BASH_SOURCE[0]}")"
source "$A/../lib/common.sh"

# run an algorithm silently with the same data -> array res
run() { read -ra res <<< "$(QUIET=1 SRC=4 DELAY=0 STEP=0 bash "$A/$1.sh" 3>&1 >/dev/null)"; }

# bars "heading" low|high value...   (uses array names)
bars() {
    local head=$1 mode=$2 i c mark len
    shift 2
    local v=("$@")
    read -r min max <<< "$(printf '%s\n' "${v[@]}" | sort -n | sed -n '1p;$p' | tr '\n' ' ')"
    best=$min; worst=$max
    [[ $mode == high ]] && best=$max worst=$min
    echo
    echo "${BOLD}$head${NC}"
    for ((i=0; i<${#v[@]}; i++))
    do
        c=$YELLOW; mark=
        [[ ${v[i]} == "$worst" ]] && c=$RED
        [[ ${v[i]} == "$best" ]] && c=$GREEN mark="★ Best for this input"
        len=$(awk -v x="${v[i]}" -v m="$max" 'BEGIN { printf "%d", (m > 0 ? x * 30 / m : 0) }')
        printf "  %-10s${c}%s${NC}%*s %s %s\n" "${names[i]}" "$(repeat '█' $len)" $((30 - len)) "" "${v[i]}" "$mark"
    done
}

title "Compare Mode (Green = best, Red = worst, Yellow = middle)"
case $1 in
cpu)
    load_cpu prio tq
    names=(FCFS SJF Priority RR); wts=(); tats=(); rts=()
    for f in fcfs sjf priority roundrobin; do run $f; wts+=(${res[0]}); tats+=(${res[1]}); rts+=(${res[2]}); done
    bars "Average Waiting Time (lower is better)" low "${wts[@]}"
    bars "Average Turnaround Time (lower is better)" low "${tats[@]}"
    bars "Average Response Time (lower is better)" low "${rts[@]}"
    why_line "Short jobs first means less waiting. Round Robin lets every process start early." ;;
fit|mft)
    if [[ $1 == fit ]]; then load_memory fit; names=("First Fit" "Best Fit" "Worst Fit"); list="first_fit best_fit worst_fit"
    else load_memory both; names=(MFT MVT); list="mft mvt"
    fi
    placed=(); utils=(); frag=()
    for f in $list; do run $f; placed+=(${res[0]}); utils+=(${res[1]}); frag+=("internal ${res[2]}${res[3]:+, external ${res[3]}}"); done
    bars "Processes Allocated (higher is better)" high "${placed[@]}"
    bars "Memory Utilization % (higher is better)" high "${utils[@]}"
    echo; echo "${BOLD}Fragmentation${NC}"
    for ((i=0; i<${#names[@]}; i++)); do echo "  ${names[i]}: ${frag[i]}"; done
    why_line "The more processes get a place, the better the memory is used." ;;
page)
    load_page
    names=(FIFO LRU); faults=(); ratio=()
    for f in fifo LRU; do run $f; faults+=(${res[0]}); ratio+=(${res[1]}); done
    bars "Page Fault (lower is better)" low "${faults[@]}"
    bars "Hit Ratio % (higher is better)" high "${ratio[@]}"
    why_line "FIFO removes the page that came first. LRU removes the page not used for a long time." ;;
esac
