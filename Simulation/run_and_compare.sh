echo "=== MODIFIED GLIBC ===" && ./double_free_modified
echo "=== BASELINE GLIBC ===" && ./double_free_baseline

echo "=== MODIFIED GLIBC ===" && ./use_after_free_pattern_modified
echo "=== BASELINE GLIBC ===" && ./use_after_free_pattern_baseline
