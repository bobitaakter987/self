
read -p "Max cylinder: " max
read -p "Head position: " head
read -p "Requests: " -a reqs
if ! [[ $max =~ ^[0-9]+$ ]] || (( max < 1 )); then
    echo "Invalid maximum cylinder!"
    exit 1
fi

if ! [[ $head =~ ^[0-9]+$ ]] || (( head > max )); then
    echo "Invalid head position!"
    exit 1
fi

if (( ${#reqs[@]} == 0 )); then
    echo "No requests entered!"
    exit 1
fi

for r in "${reqs[@]}"; do
    if ! [[ $r =~ ^[0-9]+$ ]] || (( r > max )); then
        echo "Invalid request!"
        exit 1
    fi
done
mapfile -t sorted < <(printf '%s\n' "${reqs[@]}" | sort -n)

lower=()
upper=()

for r in "${sorted[@]}"; do
    if (( r < head )); then
        lower+=("$r")
    else
        upper+=("$r")
    fi
done
lower_desc=()
for ((i=${#lower[@]}-1; i>=0; i--)); do
    lower_desc+=("${lower[i]}")
done
upper_desc=()
for ((i=${#upper[@]}-1; i>=0; i--)); do
    upper_desc+=("${upper[i]}")
done

path=()
show_result() {
    local total=0
    local prev=$head
    local out="$head"

    for p in "${path[@]}"; do
        d=$((p-prev))
        (( d < 0 )) && d=$((-d))

        total=$((total+d))
        prev=$p
        out+=" -> $p"
    done

    echo
    echo "Algorithm : $1"
    echo "Order     : $out"
    echo "Total seek: $total"
}
run_fcfs() {
    path=("${reqs[@]}")
    show_result "FCFS"
}
run_sstf() {
    path=()

    local pos=$head
    local rem=("${reqs[@]}")
    local best bd d i

    while (( ${#rem[@]} > 0 )); do
        bd=999999999
        best=0

        for i in "${!rem[@]}"; do
            d=$((rem[i]-pos))
            (( d < 0 )) && d=$((-d))

            if (( d < bd || (d == bd && rem[i] > rem[best]) )); then
                bd=$d
                best=$i
            fi
        done

        pos=${rem[best]}
        path+=("$pos")

        unset 'rem[best]'
        rem=("${rem[@]}")
    done

    show_result "SSTF"
}
run_scan() {
    if [[ $1 == right ]]; then
        path=("${upper[@]}" "$max" "${lower_desc[@]}")
    else
        path=("${lower_desc[@]}" 0 "${upper[@]}")
    fi

    show_result "SCAN ($1)"
}
run_cscan() {
    if [[ $1 == right ]]; then
        path=("${upper[@]}" "$max" 0 "${lower[@]}")
    else
        path=("${lower_desc[@]}" 0 "$max" "${upper_desc[@]}")
    fi

    show_result "C-SCAN ($1)"
}
run_look() {
    if [[ $1 == right ]]; then
        path=("${upper[@]}" "${lower_desc[@]}")
    else
        path=("${lower_desc[@]}" "${upper[@]}")
    fi

    show_result "LOOK ($1)"
}
run_clook() {
    if [[ $1 == right ]]; then
        path=("${upper[@]}" "${lower[@]}")
    else
        path=("${lower_desc[@]}" "${upper_desc[@]}")
    fi

    show_result "C-LOOK ($1)"
}
ask_dir() {
    read -p "Direction (right/left): " dir

    if [[ $dir != right && $dir != left ]]; then
        echo "Invalid direction! Using right."
        dir=right
    fi
}
while true; do

    echo
    echo "==== Disk Scheduler ===="
    echo "1) FCFS"
    echo "2) SSTF"
    echo "3) SCAN"
    echo "4) C-SCAN"
    echo "5) LOOK"
    echo "6) C-LOOK"
    echo "7) Compare all (right)"
    echo "8) Compare all (left)"
    echo "0) Exit"

    read -p "Choose: " ch

    case $ch in

        1)
            run_fcfs
            ;;

        2)
            run_sstf
            ;;

        3)
            ask_dir
            run_scan "$dir"
            ;;

        4)
            ask_dir
            run_cscan "$dir"
            ;;

        5)
            ask_dir
            run_look "$dir"
            ;;

        6)
            ask_dir
            run_clook "$dir"
            ;;

        7)
            run_fcfs
            run_sstf
            run_scan right
            run_cscan right
            run_look right
            run_clook right
            ;;

        8)
            run_fcfs
            run_sstf
            run_scan left
            run_cscan left
            run_look left
            run_clook left
            ;;

        0)
            echo "Bye!"
            exit 0
            ;;

        *)
            echo "Invalid choice!"
            ;;

    esac

done