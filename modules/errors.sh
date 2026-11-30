#!/bin/bash
# ============================================================
#  modules/errors.sh
#  Finds errors in the log and summarises them.
# ============================================================

# analyze_errors <logfile> <top_n>
analyze_errors() {
    local LOG="$1"
    local TOP="${2:-10}"

    print_header "STATUS CODE SUMMARY"

    # Column 9 of an Apache combined log is the HTTP status code.
    awk '{ print $9 }' "$LOG" \
        | grep -E '^[0-9]{3}$' \
        | sort \
        | uniq -c \
        | sort -rn \
        | while read -r count code; do
              case "$code" in
                  2*) meaning="Success" ;;
                  3*) meaning="Redirect" ;;
                  4*) meaning="Client error" ;;
                  5*) meaning="Server error" ;;
                  *)  meaning="Unknown" ;;
              esac
              printf "  %-6s %-14s %s\n" "$code" "$count" "$meaning"
          done

    # ---------- Totals ----------
    local total errors client server
    total=$(count_lines "$LOG")
    client=$(awk '$9 ~ /^4[0-9][0-9]$/ { c++ } END { print c+0 }' "$LOG")
    server=$(awk '$9 ~ /^5[0-9][0-9]$/ { c++ } END { print c+0 }' "$LOG")
    errors=$(( client + server ))

    print_header "ERROR TOTALS"
    print_row "Total requests"        "$total"
    print_row "Client errors (4xx)"   "$client"
    print_row "Server errors (5xx)"   "$server"
    print_row "Total errors"          "$errors"

    if [ "$total" -gt 0 ]; then
        local rate
        rate=$(awk -v e="$errors" -v t="$total" 'BEGIN { printf "%.2f", (e/t)*100 }')
        print_row "Error rate" "${rate} %"

        # A simple health verdict based on the error rate.
        local verdict
        verdict=$(awk -v r="$rate" 'BEGIN { if (r > 20) print "HIGH"; else if (r > 10) print "MEDIUM"; else print "LOW" }')
        case "$verdict" in
            HIGH)   warn "Error rate is HIGH. The server needs attention." ;;
            MEDIUM) warn "Error rate is MEDIUM. Worth investigating." ;;
            *)      info "Error rate is within a normal range." ;;
        esac
    fi

    # ---------- Which pages fail the most ----------
    print_header "TOP $TOP FAILING PAGES (4xx and 5xx)"
    awk '$9 ~ /^[45][0-9][0-9]$/ { print $7 }' "$LOG" \
        | sort | uniq -c | sort -rn | head -n "$TOP" \
        | awk '{ printf "  %-8s %s\n", $1, $2 }'

    # ---------- Which clients cause the most errors ----------
    print_header "TOP $TOP ERROR-CAUSING IP ADDRESSES"
    awk '$9 ~ /^[45][0-9][0-9]$/ { print $1 }' "$LOG" \
        | sort | uniq -c | sort -rn | head -n "$TOP" \
        | awk '{ printf "  %-8s %s\n", $1, $2 }'
}
