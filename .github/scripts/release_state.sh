#!/usr/bin/env bash
# release_state.sh <add-on folder> <tag prefix>: what the checked out commit (not the working tree) needs.
#   new      the version in config.yaml has no tag yet: set by hand, or its release did not finish
#   changed  files of the add-on changed since that version was released: it needs a new version
#   same     nothing to release
# Compared with the tag, not with HEAD~1 or the pushed range: a push of several commits, or a run that was cancelled in
# the queue, cannot be missed. Needs the full history and the tags (fetch-depth: 0).
set -euo pipefail
VER=$(git show "HEAD:$1/config.yaml" | grep -oP '^version:\s*"?\K[0-9][^"\s]*' | head -n1)
TAG="refs/tags/$2-v${VER}"
if ! git rev-parse -q --verify "${TAG}^{commit}" >/dev/null; then echo new
elif git diff --quiet "$TAG" HEAD -- "$1/"; then echo same
else echo changed; fi
