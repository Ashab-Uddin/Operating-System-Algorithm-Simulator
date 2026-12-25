#!/bin/bash
# Input: hand, file or last input
DATA="$(dirname "${BASH_SOURCE[0]}")/../data"

# get key min max maxCount -> result in array vals
get() {
    local line v
    vals=()
    [[ -f $F ]] || return 1
    line=$(tr -d '\r' < "$F" | grep -m1 "^$1=") || return 1
    read -ra vals <<< "${line#*=}"
    (( ${#vals[@]} >= 1 && ${#vals[@]} <= $4 )) || { bad "$1"; return 1; }
    for v in "${vals[@]}"
    do
        [[ $v =~ ^(0|[1-9][0-9]{0,6})$ ]] && (( v >= $2 && v <= $3 )) || { bad "$1"; return 1; }
    done
}
bad() { echo "${RED}$F: '$1' is invalid. Please enter it manually.${NC}"; vals=(); return 1; }

choose_source() {
    if [[ -z $SRC ]]
    then
        echo "Input: 1) Manual  2) File (data/$1.txt)"
        read_num "Choose: " 1 2; SRC=$value
    fi
    case $SRC in
        2) F=$DATA/$1.txt ;;
        4) F=$DATA/.run_$1 ;;
        *) F= ;;
    esac
    if [[ -n $F && ! -f $F ]]; then echo "${RED}Data file not found. Please enter values manually.${NC}"; F=; fi
}

# ask_list array count "label" min max
ask_list() {
    local -n arr=$1
    local i
    for ((i=0; i<$2; i++))
    do
        read_num "$3$((i+1)): " $4 $5; arr[i]=$value
    done
}

# true when a person is running it (not Compare or report re-run)
show_preview() { [[ $QUIET != 1 && $SRC != 4 ]]; }

# 1) Run  2) Edit  0) Back  -> returns 0 to edit, 1 to run
ask_action() {
    echo
    echo "1) Run   2) Edit   0) Back"
    read_num "Choose: " 0 2
    (( value == 0 )) && exit 3
    (( value == 2 ))
}

# edit_item array "label" min max
edit_item() {
    local -n list=$1
    local k
    read_num "Enter $2 number (1-${#list[@]}): " 1 ${#list[@]}; k=$value
    read_num "New value (now ${list[k-1]}): " $3 $4; list[k-1]=$value
}

# preview_cpu [prio] [tq]
preview_cpu() {
    local i P= Q=
    [[ " $* " == *" prio "* ]] && P=1
    [[ " $* " == *" tq "* ]] && Q=1
    while true
    do
        echo
        printf "${BOLD}%-10s%-8s%s${NC}\n" Process Burst "${P:+Priority}"
        for ((i=0; i<n; i++))
        do
            printf "%-10s%-8s%s\n" "P$((i+1))" "${bt[i]}" "${P:+${prio[i]}}"
        done
        [[ -n $Q ]] && echo "Quantum = $tq"
        ask_action || return 0
        value=1
        if [[ -n $P$Q ]]
        then
            echo "Edit: 1) Burst${P:+   2) Priority}${Q:+   3) Quantum}"
            read_num "Choose: " 1 3
        fi
        case $value in
            1) edit_item bt "process" 1 1000 ;;
            2) if [[ -n $P ]]; then edit_item prio "process" 0 1000; else echo "${RED}Not used here.${NC}"; fi ;;
            3) if [[ -n $Q ]]; then read_num "New quantum (now $tq): " 1 1000; tq=$value; else echo "${RED}Not used here.${NC}"; fi ;;
        esac
    done
}

# preview_memory fit | mft | mvt | both
preview_memory() {
    local i k
    while true
    do
        echo
        if [[ $1 == fit ]]
        then
            printf "${BOLD}%-10s%s${NC}\n" Block Size
            for ((i=0; i<${#block[@]}; i++)); do printf "%-10s%s\n" "B$((i+1))" "${block[i]}"; done
            echo
        fi
        printf "${BOLD}%-10s%s${NC}\n" Process Size
        for ((i=0; i<${#process[@]}; i++)); do printf "%-10s%s\n" "P$((i+1))" "${process[i]}"; done
        [[ $1 != fit ]] && echo "Total memory = $ms"
        [[ $1 == mft || $1 == both ]] && echo "Block size = $bs"
        ask_action || return 0
        case $1 in
            fit) echo "Edit: 1) Process   2) Block"; k=2 ;;
            mvt) echo "Edit: 1) Process   2) Total memory"; k=2 ;;
            *) echo "Edit: 1) Process   2) Total memory   3) Block size"; k=3 ;;
        esac
        read_num "Choose: " 1 $k
        if (( value == 1 )); then edit_item process "process" 1 1000000
        elif [[ $1 == fit ]]; then edit_item block "block" 1 1000000
        elif (( value == 2 ))
        then
            k=1; [[ $1 != mvt ]] && k=$bs
            read_num "New total memory (now $ms): " $k; ms=$value
        else read_num "New block size (now $bs): " 1 $ms; bs=$value
        fi
    done
}

# preview_page
preview_page() {
    local i
    while true
    do
        echo
        printf "${BOLD}%-10s%s${NC}\n" No. Page
        for ((i=0; i<numberOfPages; i++)); do printf "%-10s%s\n" $((i+1)) "${pages[i]}"; done
        echo "Frames = $numberOfFrames"
        ask_action || return 0
        echo "Edit: 1) Page   2) Frames"
        read_num "Choose: " 1 2
        if (( value == 1 )); then edit_item pages "page" 0 999
        else read_num "New frames (now $numberOfFrames): " 1 10; numberOfFrames=$value
        fi
    done
}

# load_cpu [prio] [tq]  (arguments name the extra data needed)
load_cpu() {
    local i
    choose_source cpu
    if get burst 1 1000 20; then bt=("${vals[@]}"); n=${#bt[@]}
    else
        F=
        read_num "Enter the number of process: " 1 20; n=$value
        ask_list bt $n "Enter the Burst time for P" 1 1000
    fi
    prio=(); tq=
    get priority 0 1000 20 && (( ${#vals[@]} == n )) && prio=("${vals[@]}")
    get quantum 1 1000 1 && tq=${vals[0]}
    [[ " $* " == *" prio "* ]] && (( ${#prio[@]} == 0 )) && ask_list prio $n "Enter the Priority for P" 0 1000
    if [[ " $* " == *" tq "* && -z $tq ]]; then read_num "Enter time quantum: " 1 1000; tq=$value; fi
    for ((i=0; i<n; i++)); do p[i]=$((i+1)); done
    show_preview && preview_cpu "$@"
    [[ $QUIET == 1 ]] || printf 'burst=%s\npriority=%s\nquantum=%s\n' "${bt[*]}" "${prio[*]}" "$tq" | grep -v '=$' > "$DATA/.run_cpu"
}

# load_memory fit | mft | mvt | both
load_memory() {
    choose_source memory
    block=(); ms=; bs=
    get block 1 1000000 20 && block=("${vals[@]}")
    get total 1 1000000 1 && ms=${vals[0]}
    get partition 1 1000000 1 && bs=${vals[0]}
    if [[ $1 == fit ]] && (( ${#block[@]} == 0 ))
    then
        read_num "Enter number of memory blocks: " 1 20
        ask_list block $value "Enter size of Block " 1 1000000
    fi
    if [[ $1 != fit && -z $ms ]]; then read_num "Enter the total memory (Bytes): " 1; ms=$value; fi
    if [[ $1 == mft || $1 == both ]] && { [[ -z $bs ]] || (( bs > ms )); }; then read_num "Enter the block size (Bytes): " 1 $ms; bs=$value; fi
    if get process 1 1000000 20; then process=("${vals[@]}")
    else
        read_num "Enter number of processes: " 1 20
        ask_list process $value "Enter size of Process " 1 1000000
    fi
    n=${#block[@]}; m=${#process[@]}
    show_preview && preview_memory $1
    n=${#block[@]}
    [[ $QUIET == 1 ]] || printf 'block=%s\nprocess=%s\ntotal=%s\npartition=%s\n' "${block[*]}" "${process[*]}" "$ms" "$bs" | grep -v '=$' > "$DATA/.run_memory"
}

load_page() {
    choose_source page
    if get pages 0 999 50; then pages=("${vals[@]}"); numberOfPages=${#pages[@]}
    else
        F=
        read_num "Enter number of pages: " 1 50; numberOfPages=$value
        ask_list pages $numberOfPages "Page " 0 999
    fi
    if get frames 1 10 1; then numberOfFrames=${vals[0]}
    else read_num "Enter number of frames: " 1 10; numberOfFrames=$value
    fi
    show_preview && preview_page
    [[ $QUIET == 1 ]] || printf 'pages=%s\nframes=%s\n' "${pages[*]}" "$numberOfFrames" > "$DATA/.run_page"
}
