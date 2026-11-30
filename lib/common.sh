#!/bin/bash
# ============================================================
#  lib/common.sh
#  Shared helper functions used by every module.
#  This file is not run directly. It is loaded using "source".
# ============================================================

# ---------- Colours for terminal output ----------
BOLD="\033[1m"
RED="\033[0;31m"
GREEN="\033[0;32m"
YELLOW="\033[0;33m"
BLUE="\033[0;34m"
RESET="\033[0m"

# ---------- Printing helpers ----------

# print_header "Some Title"  ->  prints a title with a line under it
print_header() {
    echo ""
    echo -e "${BOLD}${BLUE}=== $1 ===${RESET}"
}

# print_row "label" "value"  ->  prints a neatly aligned line
print_row() {
    printf "  %-28s %s\n" "$1" "$2"
}

info()  { echo -e "${GREEN}[INFO]${RESET} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${RESET} $1"; }
error() { echo -e "${RED}[ERROR]${RESET} $1" >&2; }

# ---------- Validation ----------

# check_file <path>  ->  exits the script if the log file is unusable
check_file() {
    local f="$1"

    if [ -z "$f" ]; then
        error "No log file given. Use -f <file>"
        exit 1
    fi
    if [ ! -e "$f" ]; then
        error "File does not exist: $f"
        exit 2
    fi
    if [ ! -f "$f" ]; then
        error "Not a regular file: $f"
        exit 2
    fi
    if [ ! -r "$f" ]; then
        error "No permission to read: $f"
        exit 3
    fi
    if [ ! -s "$f" ]; then
        error "File is empty: $f"
        exit 4
    fi
}

# ---------- Small utilities ----------

# count_lines <file>
count_lines() {
    wc -l < "$1" | tr -d ' '
}

# make_bar <count> <max>  ->  draws a simple text bar chart bar
make_bar() {
    local count=$1
    local max=$2
    local width=40
    local len=0

    if [ "$max" -gt 0 ]; then
        len=$(( count * width / max ))
    fi

    local bar=""
    local i
    for (( i = 0; i < len; i++ )); do
        bar="${bar}#"
    done
    echo "$bar"
}
