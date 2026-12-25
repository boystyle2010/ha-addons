#!/usr/bin/env bash
# check_newest.sh <add-on folder>: fails when the folder has changed on main since the checked out commit.
set -euo pipefail
git fetch -q --no-tags origin main
if ! git diff --quiet HEAD FETCH_HEAD -- "$1/"; then
    echo "::error::$1 is newer on main than in this run: nothing is built. The push that changed it has its own run; otherwise the next scheduled run or 'Run workflow' does it."
    exit 1
fi
