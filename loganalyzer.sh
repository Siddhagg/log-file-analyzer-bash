#!/bin/bash
# ============================================================
#  loganalyzer.sh
#  Main script. This is the file you actually run.
#
#  Project : Log File Analyzer using Shell Scripting
#  Course  : CSET-213 Linux and Shell Programming
# ============================================================

set -u   # stop if we use a variable that was never set

# Find the folder this script lives in, so it works from anywhere.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load the helper library and the three modules.
source "$SCRIPT_DIR/lib/common.sh"
source "$SCRIPT_DIR/modules/errors.sh"
source "$SCRIPT_DIR/modules/traffic.sh"
source "$SCRIPT_DIR/modules/report.sh"

# ---------- Default settings ----------
LOGFILE=""
TOP=10
MODE="all"
HTML_OUT=""

usage() {
cat <<EOF

LogAnalyzer - analyse a web server access log

Usage:
  ./loganalyzer.sh -f <logfile> [options]

Options:
  -f <file>   Log file to analyse            (required)
  -n <num>    How many rows in "top" lists   (default: 10)
  -m <mode>   errors | traffic | all         (default: all)
  -o <file>   Also save an HTML report here
  -h          Show this help message

Examples:
  ./loganalyzer.sh -f samples/access.log
  ./loganalyzer.sh -f samples/access.log -m errors -n 5
  ./loganalyzer.sh -f samples/access.log -o reports/report.html

EOF
}

# ---------- Read the command line options ----------
while getopts ":f:n:m:o:h" opt; do
    case "$opt" in
        f) LOGFILE="$OPTARG" ;;
        n) TOP="$OPTARG" ;;
        m) MODE="$OPTARG" ;;
        o) HTML_OUT="$OPTARG" ;;
        h) usage; exit 0 ;;
        \?) error "Unknown option: -$OPTARG"; usage; exit 1 ;;
        :)  error "Option -$OPTARG needs a value"; exit 1 ;;
    esac
done

# ---------- Check the input before doing anything ----------
if [ -z "$LOGFILE" ]; then
    usage
    exit 1
fi

check_file "$LOGFILE"

if ! [[ "$TOP" =~ ^[0-9]+$ ]] || [ "$TOP" -lt 1 ]; then
    error "-n must be a positive whole number"
    exit 1
fi

case "$MODE" in
    errors|traffic|all) ;;
    *) error "-m must be one of: errors, traffic, all"; exit 1 ;;
esac

# ---------- Run ----------
echo -e "${BOLD}LOG ANALYSIS REPORT${RESET}"
print_row "File"       "$LOGFILE"
print_row "Size"       "$(du -h "$LOGFILE" | cut -f1)"
print_row "Lines"      "$(count_lines "$LOGFILE")"
print_row "Analysed on" "$(date '+%d %b %Y %H:%M:%S')"

if [ "$MODE" = "errors" ] || [ "$MODE" = "all" ]; then
    analyze_errors "$LOGFILE" "$TOP"
fi

if [ "$MODE" = "traffic" ] || [ "$MODE" = "all" ]; then
    analyze_traffic "$LOGFILE" "$TOP"
fi

if [ -n "$HTML_OUT" ]; then
    echo ""
    generate_html "$LOGFILE" "$HTML_OUT" "$TOP"
fi

echo ""
info "Analysis complete."
exit 0
