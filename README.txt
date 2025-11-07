SectorCheck

Overview
SectorCheck is a lightweight, opinionated disk usage analysis utility built around standard Unix tools (notably du).  
The project entrypoint script is sectorcheck.sh. SectorCheck scans one or more paths, records filesystem and directory usage statistics, enumerates file counts and sizes, and produces a categorized, human-readable .txt report suitable for auditing, trend-tracking, and incident triage.

Key goals
- Fast, portable, and dependency-light — POSIX/Bash + coreutils friendly.
- Produce clear snapshots of mounted filesystems, directory sizes, file counts, and file-size distributions.
- Generate a single timestamped .txt report that can be archived or diffed for growth analysis.
- Easy to extend: JSON/CSV outputs, scheduled runs, or integration with monitoring can be added.

Features
- Mounted filesystem summary (df -hT snapshot).
- Top-level and recursive directory size summaries using du.
- File count per (top-level) directory.
- File size distribution buckets (small / medium / large / huge).
- Top-N largest files list.
- File extension/type breakdown (counts by extension).
- Timestamped human-readable .txt report for archival and comparison.

Quick start
1. Make the script executable: chmod +x sectorcheck.sh

2. Run a scan on `/` (requires root privileges to see all files in some dirs) or a specific path:

   sudo ./sectorcheck.sh /
   # or for a user-owned dir:
   ./sectorcheck.sh /home/alice/projects

3. After completion, a report file will be created in the current working directory:

   disk_usage_report_YYYY-MM-DD_HH-MM-SS.txt


Usage and options
sectorcheck.sh [SCAN_PATH]

- SCAN_PATH — optional. The root of the filesystem tree you want to examine. Defaults to `/` if omitted.

Examples
Scan root and write report: sudo ./sectorcheck.sh /

Scan a user directory: ./sectorcheck.sh /home/alice

Schedule a daily run (example cron line) — edits via `crontab -e`:

0 2 * * * /path/to/sectorcheck.sh /var --no-mail

(Consider redirecting output or using an additional wrapper to push artifacts to storage.)

Report format
The output is a single plain-text file. Sections include:

- Header with timestamp, hostname, and scanned path.
- Mounted filesystems summary (df -hT).
- Directory sizes (top-level du --max-depth=1 sorted).
- File count per top-level directory (recursive counts per subtree).
- File size distribution summary (counts of files within bucket ranges).
- Top 20 largest files (human-readable sizes).
- File extension/type breakdown (counts per extension).
- Final categorized summary including total usage.

Logs and retention
SectorCheck does not automatically rotate or delete reports. When scheduling regular runs, consider:

- Placing output into a dedicated folder (e.g., /var/log/sectorcheck/).
- Implementing rotation (e.g., find /var/log/sectorcheck -type f -mtime +90 -delete).
- Archiving older reports to compressed storage for long-term trend analysis.

Permissions and limitations
- To enumerate all files under / you will normally need root privileges. Running as non-root may omit files and directories due to permission errors.
- The script intentionally redirects many find/du permissions errors to /dev/null during scans to keep output readable. If you want to capture those errors, run without the suppression or redirect stderr to a file.
- Performance: scanning large filesystems with many small files can take time and I/O; run during maintenance windows for production systems.
- The script is designed for POSIX-like systems (Linux, many BSDs). Differences in du, find, and df flags across platforms may require minor adjustments for macOS or non-GNU toolchains.

Extending SectorCheck
Ideas for improvement:
- Add --json and --csv output options for machine parsing.
- Add a --since <previous-report-file> option to diff and show growth.
- Integrate with a simple web UI that graphs trends (e.g., using archived CSV or JSON).
- Add mailbox/email notifications with thresholds for large-disk growth.
- Add per-user and per-group breakdowns using stat or du --apparent-size.

Security considerations
- Only run SectorCheck on systems you own or have explicit permission to analyze.
- Do NOT run SectorCheck against third-party or remote filesystems unless you have explicit authorization.
- Be cautious storing reports in shared locations — reports may contain the names and paths of sensitive files.

Troubleshooting
- "Script runs forever / takes too long": limit the scan path to a subtree (e.g., /var), or use --max-depth variants in your local copy. Consider excluding large media or backup mountpoints.
- "Missing files in report": ensure you ran the script with sufficient permissions (use sudo if appropriate).
- "Weird or unsupported options errors": your system's du, find, or df may be non-GNU. Consult man pages and adjust flags accordingly.

Contributing
Contributions, bug reports, and suggestions are welcome. If you develop extensions (JSON output, CI hooks, or an improved parser), please sanitize any real-world paths or personal data before publishing patches.

Versioning
This initial version is a single-file script release. Tag future releases consistently (e.g., v0.1.0) and include changelogs for tracking.

Legal disclaimer
SectorCheck is provided as-is without warranty of any kind. The author(s) and distribution parties disclaim all liability for damages or losses arising from the use or misuse of this tool. By using SectorCheck you agree:

- You are responsible for ensuring you have the legal right to scan and analyze the filesystems and data on any systems you target.
- You will not use SectorCheck to access, exfiltrate, or otherwise manipulate systems or data that you do not have explicit authorization to operate on.
- You will follow applicable laws, regulations, and organizational policies when using this tool.

If you do not agree with these terms, do not use SectorCheck.