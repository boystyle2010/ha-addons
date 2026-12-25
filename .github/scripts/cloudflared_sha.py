#!/usr/bin/env python3
"""Reads a cloudflared release (GitHub API JSON) on stdin and prints the SHA-256 of the arm64 and the amd64 program.

Two sources: the digest GitHub computed for the uploaded file, and the list in Cloudflare's release notes. One is enough;
when both exist they must agree. Exit code 1 (and no output) when a checksum is missing or the two differ.
"""
import json, re, sys


def find(release, name):
    digests = {(a.get("digest") or "")[7:].lower() for a in release.get("assets") or [] if a.get("name") == name and (a.get("digest") or "").startswith("sha256:")}
    notes = {m.lower() for m in re.findall(r"^\W*%s:\s*([0-9a-fA-F]{64})\b" % re.escape(name), release.get("body") or "", re.M)}
    found = digests | notes
    if len(found) != 1 or not re.fullmatch(r"[0-9a-f]{64}", next(iter(found))):
        sys.exit("%s: %s" % (name, "checksums differ: %s" % sorted(found) if found else "no checksum in the release"))
    return found.pop()


if __name__ == "__main__":
    rel = json.load(sys.stdin)
    print(*[find(rel, "cloudflared-linux-" + a) for a in ("arm64", "amd64")])
