#!/bin/bash
# ============================================================
#  demo.sh
#  Guided demo of the Log File Analyzer.
#  Run it with:   bash demo.sh
#  It sets everything up, then runs the demo one step at a time.
#  Press Enter to move to the next step.
# ============================================================

# Always work from the folder this script is in.
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

# Set-up (safe to repeat): make scripts runnable and make sure the
# sample-log generator uses a variable name that Bash does not reserve.
chmod +x *.sh
sed -i 's/\bLINES\b/NUM_LINES/g' generate_sample_log.sh

# step <number> <title> <command shown on screen>
step() {
    echo ""
    echo "=============================================================="
    echo " STEP $1: $2"
    echo "=============================================================="
    echo "\$ $3"
    read -r -p "[Press Enter to run] " _
    echo ""
}

step 1 "Create 2000 lines of sample data" "./generate_sample_log.sh 2000"
./generate_sample_log.sh 2000
wc -l samples/access.log

step 2 "Look at the raw log (the problem)" "head -3 samples/access.log"
head -3 samples/access.log

step 3 "Show the help and options" "./loganalyzer.sh -h"
./loganalyzer.sh -h

step 4 "Full analysis" "./loganalyzer.sh -f samples/access.log"
./loganalyzer.sh -f samples/access.log

step 5 "Errors only, top 5 rows" "./loganalyzer.sh -f samples/access.log -m errors -n 5"
./loganalyzer.sh -f samples/access.log -m errors -n 5

step 6 "The core idea: extract, group, count, rank" "awk '{print \$9}' samples/access.log | sort | uniq -c | sort -rn"
awk '{print $9}' samples/access.log | sort | uniq -c | sort -rn

step 7 "Save the HTML report and open it in Chrome" "./loganalyzer.sh -f samples/access.log -o reports/report.html"
./loganalyzer.sh -f samples/access.log -o reports/report.html
REPORT="file://$(pwd)/reports/report.html"
opened=0
for browser in google-chrome google-chrome-stable chromium-browser chromium; do
    if command -v "$browser" >/dev/null 2>&1; then
        nohup "$browser" "$REPORT" >/dev/null 2>&1 &
        opened=1
        break
    fi
done
if [ "$opened" -eq 0 ] && command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$REPORT" >/dev/null 2>&1 &
    opened=1
fi
if [ "$opened" -eq 0 ]; then
    echo "Open this address in your browser: $REPORT"
fi
echo "(The report opens in a browser window. Switch back here when you are done.)"

step 8 "Error handling: missing file" "./loganalyzer.sh -f nofile.log; echo \$?"
./loganalyzer.sh -f nofile.log
echo "exit code: $?"

step 9 "Error handling: bad number" "./loganalyzer.sh -f samples/access.log -n abc; echo \$?"
./loganalyzer.sh -f samples/access.log -n abc
echo "exit code: $?"

# ---------- Show the code ----------
# VIEWER can be changed; "less -N" shows line numbers. Press q to go back.
VIEWER=${VIEWER:-"less -N"}

step 10 "Show the code: main script" "less -N loganalyzer.sh   (press q to go back)"
$VIEWER loganalyzer.sh

step 11 "Show the code: shared helpers" "less -N lib/common.sh   (press q to go back)"
$VIEWER lib/common.sh

step 12 "Show the code: error analysis module" "less -N modules/errors.sh   (press q to go back)"
$VIEWER modules/errors.sh

step 13 "Show the code: traffic analysis module" "less -N modules/traffic.sh   (press q to go back)"
$VIEWER modules/traffic.sh

step 14 "Show the code: HTML report module" "less -N modules/report.sh   (press q to go back)"
$VIEWER modules/report.sh

echo ""
echo "Demo finished."
