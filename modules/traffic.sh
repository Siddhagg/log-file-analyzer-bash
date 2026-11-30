#!/bin/bash
# ============================================================
#  modules/traffic.sh
#  Answers: who visited, what they asked for, and when.
# ============================================================

# analyze_traffic <logfile> <top_n>
analyze_traffic() {
    local LOG="$1"
    local TOP="${2:-10}"

    # ---------- Visitors ----------
    print_header "TOP $TOP VISITOR IP ADDRESSES"
    awk '{ print $1 }' "$LOG" \
        | sort | uniq -c | sort -rn | head -n "$TOP" \
        | awk '{ printf "  %-8s %s\n", $1, $2 }'

    local unique_ips
    unique_ips=$(awk '{ print $1 }' "$LOG" | sort -u | wc -l | tr -d ' ')
    print_row "Unique visitors" "$unique_ips"

    # ---------- Pages ----------
    print_header "TOP $TOP REQUESTED PAGES"
    awk '{ print $7 }' "$LOG" \
        | sort | uniq -c | sort -rn | head -n "$TOP" \
        | awk '{ printf "  %-8s %s\n", $1, $2 }'

    # ---------- Request methods ----------
    print_header "REQUEST METHODS"
    awk '{ gsub(/"/, "", $6); print $6 }' "$LOG" \
        | sort | uniq -c | sort -rn \
        | awk '{ printf "  %-8s %s\n", $1, $2 }'

    # ---------- Bandwidth ----------
    print_header "BANDWIDTH"
    awk '{ if ($10 ~ /^[0-9]+$/) bytes += $10 }
         END {
             printf "  %-28s %.2f MB\n", "Total data transferred", bytes/1024/1024
             if (NR > 0) printf "  %-28s %.2f KB\n", "Average response size", (bytes/NR)/1024
         }' "$LOG"

    # ---------- Activity by hour ----------
    print_header "REQUESTS PER HOUR"

    # The timestamp looks like [15/Aug/2026:14:32:07 +0530]
    # We cut out just the hour part (14) and count how often each hour appears.
    local tmp
    tmp=$(mktemp)
    awk -F'[:[]' '{ print $3 }' "$LOG" \
        | grep -E '^[0-9]{2}$' \
        | sort | uniq -c | sort -k2,2n > "$tmp"

    local max
    max=$(awk '{ if ($1 > m) m = $1 } END { print m+0 }' "$tmp")

    while read -r count hour; do
        printf "  %s:00  %-6s %s\n" "$hour" "$count" "$(make_bar "$count" "$max")"
    done < "$tmp"

    local busiest
    busiest=$(sort -rn "$tmp" | head -1)
    print_row "Busiest hour" "$(echo "$busiest" | awk '{ print $2 ":00 with " $1 " requests" }')"

    rm -f "$tmp"
}
