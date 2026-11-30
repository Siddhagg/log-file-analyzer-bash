#!/bin/bash
# ============================================================
#  generate_sample_log.sh
#  Creates a fake web server access log so we can test the
#  analyzer without needing a real server.
#  Usage: ./generate_sample_log.sh [number_of_lines]
# ============================================================

NUM_LINES=${1:-2000}
OUTFILE="samples/access.log"

mkdir -p samples
> "$OUTFILE"

IPS=("192.168.1.10" "192.168.1.25" "10.0.0.5" "172.16.0.9" "203.0.113.44"
     "198.51.100.7" "192.168.1.10" "192.168.1.10" "10.0.0.5" "203.0.113.99")

URLS=("/index.html" "/login" "/products" "/products/12" "/api/users" "/about"
      "/cart" "/checkout" "/images/logo.png" "/style.css" "/admin" "/search")

CODES=(200 200 200 200 200 200 301 302 404 404 403 500 503)

AGENTS=("Mozilla/5.0 (Windows NT 10.0)" "Mozilla/5.0 (X11; Linux x86_64)"
        "curl/7.68.0" "Mozilla/5.0 (iPhone; CPU iPhone OS 15_0)")

METHODS=(GET GET GET GET POST POST PUT DELETE)

for ((i = 0; i < NUM_LINES; i++)); do
    ip=${IPS[$RANDOM % ${#IPS[@]}]}
    url=${URLS[$RANDOM % ${#URLS[@]}]}
    code=${CODES[$RANDOM % ${#CODES[@]}]}
    agent=${AGENTS[$RANDOM % ${#AGENTS[@]}]}
    method=${METHODS[$RANDOM % ${#METHODS[@]}]}
    size=$((RANDOM % 9000 + 200))

    day=$((RANDOM % 28 + 1))
    hour=$((RANDOM % 24))
    min=$((RANDOM % 60))
    sec=$((RANDOM % 60))

    printf '%s - - [%02d/Aug/2026:%02d:%02d:%02d +0530] "%s %s HTTP/1.1" %s %s "-" "%s"\n' \
        "$ip" "$day" "$hour" "$min" "$sec" "$method" "$url" "$code" "$size" "$agent" \
        >> "$OUTFILE"
done

echo "Created $OUTFILE with $NUM_LINES lines."
