#!/usr/bin/env python3
"""Changelog of Cloudflared and Tailscale: runs the changelog step taken from the workflow itself in a small repository, with
stand-ins for curl, gh and the script that reads the notes of the program."""
import json, os, re, subprocess, sys, tempfile
import yaml

HERE = os.path.dirname(os.path.abspath(__file__))
WF = os.path.join(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "workflows"), "")
FAILS = []


def check(name, ok, info=""):
    print(("  ok   " if ok else "  FAIL ") + name + ("" if ok else "\n" + str(info)))
    if not ok:
        FAILS.append(name)


def entry(v, text):
    return "## %s\n_Released: 2026-12-01_\n\n%s" % (v, text)


class Addon:
    def __init__(self, name):
        self.name, self.d = name, tempfile.mkdtemp()
        self.v = "v" if name == "tailscale" else ""
        self.w = self.d + "/w"
        os.makedirs(self.w + "/.github/scripts"); os.makedirs(self.w + "/" + name); os.makedirs(self.d + "/bin")
        subprocess.run(["cp", HERE + "/addon_changelog.py", self.w + "/.github/scripts/"], check=True)
        for c, var in (("curl", "UPSTREAM"), ("gh", "OURS")):
            open(self.d + "/bin/" + c, "w").write('#!/bin/sh\ncat "$%s"\n' % var); os.chmod(self.d + "/bin/" + c, 0o755)
        open(self.d + "/extract.py", "w").write("import sys\nprint('### Integrity\\n- pkg_%s\\n\\n### Upstream %s (since %s)' % (sys.argv[1], sys.argv[1], sys.argv[2]))\n")
        self.git("init", "-q", "-b", "main"); self.git("config", "user.name", "t"); self.git("config", "user.email", "t@example.invalid")
        self.write("config.yaml", 'version: "1.0.12"\n'); self.write("README.md", "x\n")
        self.write("Dockerfile", "ARG TAILSCALE_VERSION=v1.6.6\nARG CLOUDFLARED_VERSION=1.6.6\nFROM ghcr.io/home-assistant/base:3.24\n")
        self.write("CHANGELOG.md", "# Changelog\n\n" + entry("1.0.12", "file text 12") + "\n\n---\n\n" + entry("1.0.11", "file text 11") + "\n\n---\n\n## Tailscale v1.6.5\nprogram\n\n---\n")
        self.commit("release"); self.git("tag", name + "-v1.0.12")
        self.ours = [{"tag_name": name + "-v1.0.12", "body": entry("1.0.12", "corrected text 12").replace("\n", "\r\n")},
                     {"tag_name": name + "-v1.0.10", "body": entry("1.0.10", "release text 10")},
                     {"tag_name": name + "-v1.0.9", "body": entry("1.0.7", "description of another version")},
                     {"tag_name": "other-v1.0.11", "body": entry("1.0.11", "another add-on")}]

    def git(self, *a):
        subprocess.run(["git", *a], cwd=self.w, check=True, capture_output=True)

    def write(self, f, text):
        open(os.path.join(self.w, self.name, f), "w").write(text)

    def commit(self, msg):
        self.git("add", "-A"); self.git("commit", "-q", "--allow-empty", "-m", msg)

    def build(self, new, old="1.6.6", upstream=("1.6.7", "1.6.6", "1.6.5", "1.6.4", "1.6.3")):
        wf = {"tailscale": "update-tailscale.yml", "cloudflared": "auto-update.yml"}[self.name]
        steps = [s for j in yaml.safe_load(open(WF + wf, encoding="utf-8"))["jobs"].values() for s in j.get("steps", [])]
        run = [s["run"] for s in steps if s.get("name") in ("Update Dockerfile, config.yaml, Badges & Changelog", "Apply updates, sync Badges and generate Changelog")]
        assert len(run) == 1
        run = run[0].split("# A push alone is no reason to build")[0].replace("/tmp/extract_ts.py", self.d + "/extract.py").replace("/tmp/extract_cf.py", self.d + "/extract.py")
        rel = [{"tag_name": self.v + x, "draft": False, "prerelease": False, "published_at": "2026-12-05T00:00:00Z", "body": ""} for x in upstream]
        rel.insert(0, dict(rel[0], tag_name=self.v + "9.9.9", prerelease=True))
        json.dump(rel, open(self.d + "/up", "w"))
        if self.ours is not None:
            json.dump(self.ours, open(self.d + "/ours", "w"))
        upd = "true" if new != old else "false"
        env = dict(os.environ, PATH=self.d + "/bin:" + os.environ["PATH"], UPSTREAM=self.d + "/up", OURS=self.d + ("/ours" if self.ours is not None else "/none"), GH_TOKEN="x",
                   NEW_TAG="v" + new, NEW_VER=new, OLD_VER="1.0.12", OLD_TS=old, NEW_BASE="3.24", OLD_BASE="3.24", NEW_ADDON_VER="1.0.13", TS_UPDATE="1" if new != old else "0", ALPINE_UPDATE="0",
                   UPDATE_NEEDED="true", CF_UPDATED=upd, ALPINE_UPDATED="false", FORCE_MIGRATE="false", NEW_CF=new, NEW_ALPINE="3.24", CUR_CF=old, CUR_ALPINE="3.24",
                   CURRENT_ADDON_VERSION="1.0.12", FINAL_VERSION="1.0.13", STATE="changed", CF_SHAS="a b")
        p = subprocess.run(["bash", "-c", run], cwd=self.w, env=env, capture_output=True, text=True)
        text = open(self.w + "/" + self.name + "/CHANGELOG.md").read()
        if p.returncode:
            text = "exit %d %s" % (p.returncode, p.stderr)
        return text, text.split("\n---\n")[0], re.findall(r"^## (.*)$", text, flags=re.M)


for name in ("tailscale", "cloudflared"):
    print(name)
    title = "Tailscale v" if name == "tailscale" else "Cloudflared "
    a = Addon(name)
    a.write("run.sh", "1\n"); a.commit("The `exit node` stays off")
    a.write("run.sh", "2\n"); a.commit("Second fix"); a.write("x", "3\n"); a.commit("typo [skip ci]"); a.write("x", "4\n"); a.commit("Update run.sh")
    open(a.w + "/elsewhere", "w").write("x"); a.commit("Another add-on")
    text, first, heads = a.build("1.6.6")
    check("a newer version of the program that is not in the image is not described", "1.6.7" not in text and "pkg_1.6.6" in first and "Upstream 1.6.6 (since 1.6.5)" in first, text)
    check("our commits since the last release, no noise, nothing of another add-on", re.findall(r"^- \*\*Update:\*\* (.*)$", first, flags=re.M) == ["Second fix", "The exit node stays off"], first)
    check("earlier entries stay, a corrected release description is taken over", heads == ["1.0.13", "1.0.12", "1.0.11", "1.0.10"] and "corrected text 12" in text
          and "file text 12" not in text and "file text 11" in text and "another" not in text, text)
    a.ours = None
    check("GitHub does not answer: the entries of the file", a.build("1.6.6")[2] == ["1.0.13", "1.0.12", "1.0.11"], a.build("1.6.6")[0])

    a = Addon(name)
    text, first, heads = a.build("1.6.6", "1.6.4")
    check("update over two versions: the one in between has its own entry", heads[:4] == ["1.0.13", title + "1.6.5", "1.0.12", "1.0.11"], text)
    check("no commit of ours: no empty section", "Changed in the Add-on" not in text, text)
    text, first, heads = a.build("1.6.6", upstream=("1.6.8", "1.6.7"))
    check("the version in the image is not in the list any more", "pkg_1.6.6" in first and "1.6.7" not in text and heads[0] == "1.0.13", text)
print("ADDON CHANGELOG TEST " + ("FAILED: %d" % len(FAILS) if FAILS else "PASSED"))
sys.exit(1 if FAILS else 0)
