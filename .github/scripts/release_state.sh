#!/usr/bin/env bash
# release_state.sh <add-on folder> <tag prefix>: what the checked out commit (not the working tree) needs.
#   new      the version in config.yaml has no tag yet: set by hand, or its release did not finish
#   changed  files of the add-on changed since that version was released: it needs a new version
#   held     the same, but every commit that did it says [skip ci]: a scheduled run does not release it by
#            itself; it goes out with the next push, "Run workflow" or upstream update, whichever comes first
#   same     nothing to release
# Compared with the tag, not with HEAD~1 or the pushed range, so a push of several commits cannot be missed. A push whose
# run failed or was cancelled before its version was committed stays "changed": the next scheduled run releases it.
# Needs the full history and the tags (fetch-depth: 0).
set -euo pipefail
VER=$(git show "HEAD:$1/config.yaml" | grep -oP '^version:\s*"?\K[0-9][^"\s]*' | head -n1)
TAG="refs/tags/$2-v${VER}"
if ! git rev-parse -q --verify "${TAG}^{commit}" >/dev/null; then echo new
elif git diff --quiet "$TAG" HEAD -- "$1/"; then echo same
else
    ALL=$(git rev-list --count "$TAG..HEAD" -- "$1/")
    SKIP=$(git rev-list --count -E -i --grep='\[(skip ci|ci skip|no ci|skip actions|actions skip)\]' "$TAG..HEAD" -- "$1/")
    if [ "$ALL" -gt 0 ] && [ "$ALL" = "$SKIP" ]; then echo held; else echo changed; fi
fi
