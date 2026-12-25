#!/usr/bin/env python3
"""Parts of the changelog of the Cloudflared and Tailscale add-ons (auto-update.yml, update-tailscale.yml).

  upto <built> < releases.json          the stable upstream releases up to the version that is really built, newest first. A
                                        newer one (not taken yet, for example its files are not published) is left out; the
                                        built one is added when the list does not have it
  count <built> <old> < releases.json   how many of them are new since <old>: 1 to 4
  notes <folder> <tag prefix>           our own commits to the add-on since its last release, or nothing
  older <folder> <tag prefix> <version> the entries before <version>: from the GitHub releases (a description corrected there
                                        is taken over), else from the CHANGELOG.md of the checked out commit; at most 9
"""
import json, re, subprocess, sys

NOISE = re.compile(r"^(chore\(|Add files via upload|(Update|Create|Delete|Rename) \S+$)|\[(skip ci|ci skip|no ci|skip actions|actions skip)\]", re.I)


def num(v):
    m = re.fullmatch(r"v?(\d+)\.(\d+)\.(\d+)", v or "")
    return tuple(map(int, m.groups())) if m else None


def run(*a):
    r = subprocess.run(a, capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else ""


def upto(built):
    rel = [r for r in json.load(sys.stdin) if not r.get("draft") and not r.get("prerelease") and num(r.get("tag_name"))]
    rel = [r for r in rel if num(r["tag_name"]) <= num(built)]
    if not any(num(r["tag_name"]) == num(built) for r in rel):
        rel.append({"tag_name": built, "published_at": "", "body": "", "draft": False, "prerelease": False, "assets": []})
    return sorted(rel, key=lambda r: num(r["tag_name"]), reverse=True)


def notes(folder, prefix):
    last = run("git", "describe", "--tags", "--match", prefix + "-v[0-9]*", "--abbrev=0").strip()
    log = run("git", "log", "--no-merges", "--pretty=%s", (last + "..HEAD") if last else "HEAD", "--", folder + "/")
    lines = [s for s in re.sub(r'["`]', "", log).split("\n") if s and not NOISE.search(s)][:40]
    if lines:
        print("### 🔧 What's Changed in the Add-on\n" + "\n".join("- **Update:** " + s for s in lines) + "\n")


def entries(text):
    """version -> entry, only entries of the add-on (## 1.2.3), not those of the program (## Tailscale v1.2.3)"""
    out = {}
    for part in re.split(r"\n---[ \t]*(?:\n|$)", text.replace("\r", "")):
        part = re.sub(r"^#\s+Changelog\s*", "", part.strip(), flags=re.I).strip()
        m = re.match(r"## (\d+\.\d+\.\d+)[ \t]*(?:\n|$)", part)
        if m:
            out.setdefault(num(m[1]), part)
    return out


def older(folder, prefix, version):
    found = entries(run("git", "show", "HEAD:" + folder + "/CHANGELOG.md"))
    try:
        releases = json.loads(run("gh", "api", "repos/{owner}/{repo}/releases?per_page=100") or "[]")
    except ValueError:
        releases = []
    for r in releases:
        tag = r.get("tag_name") or ""
        v = num(tag[len(prefix) + 2:]) if tag.startswith(prefix + "-v") else None
        e = entries(r.get("body") or "")
        if v and not r.get("draft") and v in e:
            found[v] = e[v]
    for v in sorted((v for v in found if v < num(version)), reverse=True)[:9]:
        print(found[v] + "\n\n---\n")


cmd, args = sys.argv[1], sys.argv[2:]
if cmd == "upto":
    json.dump(upto(*args), sys.stdout)
elif cmd == "count":
    print(min(4, max(1, sum(num(r["tag_name"]) > (num(args[1]) or (0,)) for r in upto(args[0])))))
else:
    {"notes": notes, "older": older}[cmd](*args)
