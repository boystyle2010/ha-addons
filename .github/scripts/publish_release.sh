#!/usr/bin/env bash
# Last step of an add-on release, after its images were pushed with their version tag only:
#   1. commit the new version to main: from here on Home Assistant offers it, and the images it asks for exist
#   2. point :latest at them
#   3. git tag + GitHub release on exactly that commit
# When this add-on was changed on main during the build, step 1 refuses and nothing after it runs. Other changes on main are kept.
#
# Environment: ADDON (folder), IMAGE (without -<arch>), TAG_PREFIX, TITLE, VERSION, COMMIT_MSG, SHOULD_RELEASE, GH_TOKEN
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)

# Keep-alive (đặt tại .github/.keepalive để GITHUB_TOKEN được phép ghi)
PATHS=("${ADDON}/")
if [ $(( ($(date +%s) - $(git log -1 --format=%ct)) / 86400 )) -ge 45 ]; then
    echo "Last automated keep-alive check: $(date -u '+%Y-%m-%d %H:%M:%S UTC')" > .github/.keepalive
    PATHS+=(".github/.keepalive")
fi

OID=$(TOKEN="$GH_TOKEN" python3 "$HERE/commit_to_main.py" "$COMMIT_MSG" "${PATHS[@]}")
if [ -n "$OID" ]; then
    git fetch -q --no-tags origin main
    git checkout -q -f -B main "$OID"
    echo "pushed=true" >> "$GITHUB_OUTPUT"
else
    OID=$(git rev-parse HEAD)
    echo "pushed=false" >> "$GITHUB_OUTPUT"
fi
[ "$SHOULD_RELEASE" = "true" ] || exit 0

for ARCH in aarch64 amd64; do
    # A plain copy: :latest has the same digest as the version
    docker buildx imagetools create --prefer-index=false --tag "${IMAGE}-${ARCH}:latest" "${IMAGE}-${ARCH}:${VERSION}"
done

NOTES=$(mktemp)
python3 - "${ADDON}/CHANGELOG.md" > "$NOTES" <<'PY'
import re, sys
text = re.sub(r"^#\s+Changelog\s*", "", open(sys.argv[1], encoding="utf-8").read(), flags=re.I).strip()
print(text.split("\n---\n")[0].strip())
PY
TAG="${TAG_PREFIX}-v${VERSION}"
git tag -f "$TAG" "$OID"
git push origin "refs/tags/${TAG}" --force
if gh release view "$TAG" >/dev/null 2>&1; then
    gh release edit "$TAG" --title "${TITLE} v${VERSION}" --notes-file "$NOTES" --latest
else
    gh release create "$TAG" --title "${TITLE} v${VERSION}" --notes-file "$NOTES" --latest
fi
