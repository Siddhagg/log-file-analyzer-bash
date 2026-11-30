# LogAnalyzer — Log File Analyzer using Shell Scripting

**Course:** CSET-213 Linux and Shell Programming
**Type:** Mini-project (individual)

A Bash tool that reads a web server access log and reports what actually happened on the server: how many errors occurred, which pages failed, who visited, what they requested, and when traffic peaked. Output goes to the terminal, and optionally to an HTML page you can open in a browser.

---

## Folder structure

```
log-analyzer/
├── loganalyzer.sh          Main script — this is what you run
├── generate_sample_log.sh  Creates a fake log file for testing
├── lib/
│   └── common.sh           Shared helpers (colours, validation, bar chart)
├── modules/
│   ├── errors.sh           Module 1 — error and status code analysis
│   ├── traffic.sh          Module 2 — visitors, pages, bandwidth, hourly traffic
│   └── report.sh           Module 3 — HTML report generation
├── samples/
│   └── access.log          Generated test data
└── reports/
    └── report.html         Generated output
```

---

## Quick demo (one command)

```bash
bash demo.sh
```

Sets everything up and runs the whole demo step by step. Press Enter to move to the next step.

---

## Setup (run once)

```bash
cd log-analyzer
chmod +x loganalyzer.sh generate_sample_log.sh
./generate_sample_log.sh 2000
```

That creates `samples/access.log` with 2000 fake log lines so you can test without a real server.

---

## How to run

```bash
# Full analysis
./loganalyzer.sh -f samples/access.log

# Only the error section, top 5 rows
./loganalyzer.sh -f samples/access.log -m errors -n 5

# Only the traffic section
./loganalyzer.sh -f samples/access.log -m traffic

# Full analysis plus an HTML report
./loganalyzer.sh -f samples/access.log -o reports/report.html

# Help
./loganalyzer.sh -h
```

### Options

| Option | Meaning | Default |
|--------|---------|---------|
| `-f` | Log file to analyse (required) | — |
| `-n` | Number of rows in "top" lists | 10 |
| `-m` | Section to run: `errors`, `traffic`, `all` | all |
| `-o` | Also save an HTML report to this path | none |
| `-h` | Show help | — |

### Exit codes

| Code | Meaning |
|------|---------|
| 0 | Success |
| 1 | Bad or missing option |
| 2 | File not found or not a regular file |
| 3 | No permission to read the file |
| 4 | File is empty |

---

## What it reports

**Errors module**
- Count of every HTTP status code, labelled Success / Redirect / Client error / Server error
- Total requests, 4xx count, 5xx count, overall error rate as a percentage
- A verdict of LOW / MEDIUM / HIGH based on that rate
- Top failing pages and top error-causing IP addresses

**Traffic module**
- Top visitor IP addresses and the count of unique visitors
- Top requested pages
- Breakdown of request methods (GET, POST, PUT, DELETE)
- Total bandwidth and average response size
- Requests per hour, drawn as a text bar chart, plus the busiest hour

**Report module**
- A styled HTML page with summary cards and tables for all of the above

---

## Module overview

| Module | Does | File |
|--------|------|------|
| Errors | Error and status code analysis | `modules/errors.sh` |
| Traffic | Traffic and time-based analysis | `modules/traffic.sh` |
| Report | HTML report | `modules/report.sh` |
| Main | Options parsing, validation, running the modules | `loganalyzer.sh` |

`lib/common.sh` holds the helpers shared by all of them.

---

## Linux and shell concepts demonstrated

- Shell scripting: functions, `if`, `case`, `while`, `for`, arrays, local variables
- Modular design using `source` to load a library and separate modules
- Command-line argument parsing with `getopts`, including invalid-option handling
- Text processing: `awk`, `sed`, `grep` with regular expressions, `cut`, `sort`, `uniq -c`, `head`, `wc`, `tr`
- Field separators in `awk` (`-F'[:[]'`) to split timestamps
- Pipes and I/O redirection, including writing errors to stderr with `>&2`
- Here-documents (`<<EOF`) for multi-line output
- File tests (`-e`, `-f`, `-r`, `-s`) and permission checks
- Meaningful exit codes
- Temporary files with `mktemp` and cleanup with `rm`
- `date`, `du`, `dirname`, `basename`, `mkdir -p`
- ANSI colour codes for terminal formatting

---

## Testing it handles bad input

```bash
./loganalyzer.sh                          # no file given  -> usage + exit 1
./loganalyzer.sh -f nofile.log            # missing file   -> exit 2
./loganalyzer.sh -f samples/access.log -n abc   # bad number -> exit 1
./loganalyzer.sh -f samples/access.log -m xyz   # bad mode   -> exit 1
./loganalyzer.sh -x                       # unknown option -> exit 1
```

Showing these during evaluation is worth marks. Most teams only demo the happy path.

---

## Using a real log file

The script expects the Apache/Nginx combined log format, which is the standard. On a machine with a web server installed:

```bash
./loganalyzer.sh -f /var/log/apache2/access.log
./loganalyzer.sh -f /var/log/nginx/access.log
```

If you get a permission error, that is the script's `-r` check working correctly. Use `sudo` or copy the file first.

---

## Ideas if you want to extend it

- Add a `-d` option to filter by a specific date
- Detect suspicious activity, such as one IP causing an unusually high share of 404s
- Add CSV export alongside the HTML report
- Compare two log files and report what changed
