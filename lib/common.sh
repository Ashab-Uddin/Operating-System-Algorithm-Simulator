#!/bin/bash
# Common color, input and drawing functions

RED=$'\e[31m'; GREEN=$'\e[32m'; YELLOW=$'\e[33m'; BLUE=$'\e[34m'
MAGENTA=$'\e[35m'; CYAN=$'\e[36m'; BOLD=$'\e[1m'; DIM=$'\e[2m'; NC=$'\e[0m'
COLORS=("$GREEN" "$YELLOW" "$BLUE" "$MAGENTA" "$CYAN" "$RED")

DELAY=${DELAY:-0.3}     # animation speed (seconds)

pause() {
    [[ $QUIET == 1 ]] && return
    if [[ $STEP == 1 ]]; then read -r -p "  [Enter]" _
    elif [[ $DELAY != 0 ]]; then sleep "$DELAY"
    fi
}
why_line() { echo "  ${CYAN}Reason: $1${NC}"; }
# send numbers to Compare Mode
result() { [[ $QUIET != 1 ]] || echo "$*" >&3; }

# Response time, then result for compare
cpu_extra() {
    local s t=0 sum=0 seen=()
    for ((s=0; s<${#seg_p[@]}; s++))
    do
        if [[ -z ${seen[seg_p[s]]} ]]; then seen[seg_p[s]]=1; sum=$((sum + t)); fi
        t=$((t + seg_len[s]))
    done
    echo "${GREEN}Average Response Time = $(average $sum $n)${NC}"
    result "$(average $total_wt $n) $(average $total_tat $n) $(average $sum $n)"
}

# color of process number $1 (starts from 1)
pcolor() { printf "%s" "${COLORS[$(( ($1 - 1) % ${#COLORS[@]} ))]}"; }

title() {
    echo
    echo "${BOLD}${CYAN}===== $1 =====${NC}"
}

# read_num "prompt" [min] [max]  -> result is stored in $value
read_num() {
    local min=${2:-0} max=${3:-1000000}
    while true
    do
        read -r -p "$1" value || { echo; exit 1; }
        if [[ $value =~ ^[0-9]{1,7}$ ]] && (( 10#$value >= min && 10#$value <= max ))
        then
            value=$((10#$value))
            return
        fi
        echo "${RED}Invalid input! Enter a number from $min to $max.${NC}"
    done
}

# repeat character $1, $2 times
repeat() {
    local k out=""
    for ((k=0; k<$2; k++)); do out+="$1"; done
    printf "%s" "$out"
}

average() { awk -v t="$1" -v n="$2" 'BEGIN { printf "%.2f", t / n }'; }

# Animated CPU execution. Uses arrays: seg_p (process no) and seg_len (time)
animate_cpu() {
    local s k t=0 width c
    echo
    echo "${BOLD}CPU Execution:${NC}"
    for ((s=0; s<${#seg_p[@]}; s++))
    do
        why_line "${why[s]}"
        c=$(pcolor "${seg_p[s]}")
        width=${seg_len[s]}
        (( width > 30 )) && width=30
        printf "  t=%-4d ${c}P%-3d " "$t" "${seg_p[s]}"
        for ((k=0; k<width; k++))
        do
            printf "█"
            [[ $DELAY == 0 || $STEP == 1 || $QUIET == 1 ]] || sleep 0.05
        done
        t=$((t + seg_len[s]))
        printf "${NC} -> %d\n" "$t"
        pause
    done
}

gantt_chart() {
    local s t=0 w label left right c
    local bar="  " times="  0"
    local used=0
    echo
    echo "${BOLD}Gantt Chart:${NC}"
    for ((s=0; s<${#seg_p[@]}; s++))
    do
        w=${seg_len[s]}
        (( w < 6 )) && w=6
        (( w > 12 )) && w=12

        # start a new row if the line is too long
        if (( used + w + 1 > 70 ))
        then
            echo "$bar|"
            echo "$times"
            bar="  "
            times=$(printf "  %d" "$t")
            used=0
        fi

        label="P${seg_p[s]}"
        left=$(( (w - ${#label}) / 2 ))
        right=$(( w - ${#label} - left ))
        c=$(pcolor "${seg_p[s]}")
        bar+="|${c}$(repeat '▒' $left)${BOLD}${label}${NC}${c}$(repeat '▒' $right)${NC}"

        t=$((t + seg_len[s]))
        times+=$(printf "%*d" $((w + 1)) "$t")
        used=$((used + w + 1))
    done
    echo "$bar|"
    echo "$times"
}

# draw_block blockNo blockSize usedSize processNo(0 = free)
draw_block() {
    local width=30 fill=0 c
    if (( $4 > 0 && $2 > 0 ))
    then
        fill=$(( $3 * width / $2 ))
        (( fill < 1 && $3 > 0 )) && fill=1
    fi
    c=$(pcolor $(( $4 > 0 ? $4 : 1 )))
    printf "  B%-3d |${c}%s${NC}${DIM}%s${NC}| %d" "$1" "$(repeat '█' $fill)" "$(repeat '░' $((width - fill)))" "$2"
    if (( $4 > 0 ))
    then
        printf "  ${c}P%d (%d)${NC}" "$4" "$3"
    else
        printf "  ${DIM}Free${NC}"
    fi
    echo
}
source "$(dirname "${BASH_SOURCE[0]}")/input.sh"


# draw_frames fault|hit : uses memory[], numberOfFrames and page $i
draw_frames() {
    local k v c ch left colors=("$YELLOW" "$BLUE" "$MAGENTA" "$CYAN")
    printf "  Page %-4s|" "${pages[i]}"
    for ((k=0; k<numberOfFrames; k++))
    do
        v=${memory[k]}; ch='▒'
        if (( v == -1 )); then c=$DIM; ch='░'; v=-
        elif (( v == pages[i] )); then ch='█'; [[ $1 == hit ]] && c=$GREEN || c=$RED
        else c=${colors[v % 4]}
        fi
        left=$(( (7 - ${#v}) / 2 ))
        printf "${c}%s${NC}${BOLD}%s${NC}${c}%s${NC}|" "$(repeat $ch $left)" "$v" "$(repeat $ch $((7 - left - ${#v})))"
    done
}
