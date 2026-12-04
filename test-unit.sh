#!/bin/bash

# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Andexor Network, Inc.
# Author: Ed Jenkins <ed@andexor.net>

# Checks the repo's files: shell syntax and straight quotes. Feature 001 adds the app's tests.

set -Eeuo pipefail
trap 'echo "FAILED: $0 stopped at line ${LINENO}" >&2' ERR
cd "$(dirname "$0")"

for script in *.sh; do
    bash -n "${script}"
done

python3 -I - <<'PY'
import re
import subprocess
import sys

curly = {chr(code) for code in range(0x2018, 0x2020)}
entity = re.compile("&[lr][sd]quo;")
files = subprocess.run(
    ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
    capture_output=True, check=True, text=True,
).stdout.split("\0")
bad: list[str] = []
for name in filter(None, files):
    try:
        with open(name, encoding="utf-8") as handle:
            text = handle.read()
    except (UnicodeDecodeError, FileNotFoundError):
        continue  # a binary file, or one deleted and not yet staged
    except OSError as error:
        sys.exit(f"FAILED: reading {name}: {type(error).__name__}: {error}")
    for number, line in enumerate(text.split("\n"), 1):
        if curly & set(line) or entity.search(line):
            bad.append(f"{name}:{number}")
if bad:
    sys.exit("FAILED: typographic quotes in " + ", ".join(bad))
PY
echo "OK"
