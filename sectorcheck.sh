#!/bin/bash
# Disk Usage Analyzer Script
# Collects mounted filesystems, per-directory size, file counts, and file size stats.

REPORT_FILE="disk_usage_report_$(date +%F_%H-%M-%S).txt"
SCAN_PATH="${1:-/}" # default path is root if not specified

echo "=============================================" | tee -a "$REPORT_FILE"
echo " Disk Usage Report - $(date)" | tee -a "$REPORT_FILE"
echo " Hostname: $(hostname)" | tee -a "$REPORT_FILE"
echo " Scanned Path: $SCAN_PATH" | tee -a "$REPORT_FILE"
echo "=============================================" | tee -a "$REPORT_FILE"
echo "" | tee -a "$REPORT_FILE"

### 1. Mounted filesystems summary
echo ">>> Mounted Filesystems (df -hT):" | tee -a "$REPORT_FILE"
df -hT | tee -a "$REPORT_FILE"
echo "" | tee -a "$REPORT_FILE"

### 2. Directory sizes
echo ">>> Directory Sizes (Top Level):" | tee -a "$REPORT_FILE"
du -h --max-depth=1 "$SCAN_PATH" 2>/dev/null | sort -hr | tee -a "$REPORT_FILE"
echo "" | tee -a "$REPORT_FILE"

### 3. File count per directory
echo ">>> File Counts (Top Level):" | tee -a "$REPORT_FILE"
for dir in "$SCAN_PATH"/*/; do
    [ -d "$dir" ] || continue
    count=$(find "$dir" -type f 2>/dev/null | wc -l)
    echo "$(basename "$dir"): $count files" | tee -a "$REPORT_FILE"
done
echo "" | tee -a "$REPORT_FILE"

### 4. File size distribution
echo ">>> File Size Distribution (bytes):" | tee -a "$REPORT_FILE"
find "$SCAN_PATH" -type f 2>/dev/null -printf "%s\n" | \
    awk '
        {total+=$1; count++;
        if($1<1048576) small++;
        else if($1<10485760) medium++;
        else if($1<104857600) large++;
        else huge++}
        END{
            print "Total files: "count;
            print "Total size (bytes): "total;
            print "Small (<1MB): "small;
            print "Medium (1–10MB): "medium;
            print "Large (10–100MB): "large;
            print "Huge (>100MB): "huge;
        }' | tee -a "$REPORT_FILE"
echo "" | tee -a "$REPORT_FILE"

### 5. Top 20 largest files
echo ">>> Top 20 Largest Files:" | tee -a "$REPORT_FILE"
find "$SCAN_PATH" -type f -exec du -h {} + 2>/dev/null | sort -hr | head -n 20 | tee -a "$REPORT_FILE"
echo "" | tee -a "$REPORT_FILE"

### 6. Categorized Summary
echo "=============================================" | tee -a "$REPORT_FILE"
echo " Summary by Category" | tee -a "$REPORT_FILE"
echo "=============================================" | tee -a "$REPORT_FILE"

# Total disk usage summary
total_usage=$(du -sh "$SCAN_PATH" 2>/dev/null | awk '{print $1}')
echo "Total Usage for $SCAN_PATH: $total_usage" | tee -a "$REPORT_FILE"

# File type breakdown (by extension)
echo "" | tee -a "$REPORT_FILE"
echo ">>> File Type Breakdown (by extension):" | tee -a "$REPORT_FILE"
find "$SCAN_PATH" -type f 2>/dev/null | awk -F. '{if(NF>1) ext=$NF; else ext="none"; count[ext]++} END {for(e in count) printf "%-10s : %d files\n", e, count[e]}' | sort -k2 -nr | tee -a "$REPORT_FILE"

echo "" | tee -a "$REPORT_FILE"
echo "Report saved to: $REPORT_FILE"
echo "Done."
