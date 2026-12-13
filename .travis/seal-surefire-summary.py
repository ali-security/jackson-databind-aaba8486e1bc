#!/usr/bin/env python3
"""Print a per-test skip report and a TOTAL line from surefire XML reports.

Exits 1 when any test failed or errored, or when no report was found.
"""
import glob
import os
import sys
import xml.etree.ElementTree as ET


def main(report_dir):
    files = sorted(glob.glob(os.path.join(report_dir, "TEST-*.xml")))
    total = failures = errors = skipped = 0
    skip_lines = []
    fail_lines = []
    for path in files:
        root = ET.parse(path).getroot()
        for case in root.iter("testcase"):
            total += 1
            name = "%s.%s" % (case.get("classname"), case.get("name"))
            skip = case.find("skipped")
            if skip is not None:
                skipped += 1
                reason = skip.get("message") or "@Ignore / assumption (no message)"
                skip_lines.append("SKIPPED: %s -- %s" % (name, reason))
            elif case.find("failure") is not None:
                failures += 1
                fail_lines.append("FAILED: %s" % name)
            elif case.find("error") is not None:
                errors += 1
                fail_lines.append("ERROR: %s" % name)
    passed = total - failures - errors - skipped
    print("Surefire report files: %d" % len(files))
    for line in fail_lines:
        print(line)
    for line in skip_lines:
        print(line)
    print(
        "TOTAL: Tests run: %d, Passed: %d, Failures: %d, Errors: %d, Skipped: %d"
        % (total, passed, failures, errors, skipped)
    )
    return 1 if (failures or errors or not files) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "target/surefire-reports"))
