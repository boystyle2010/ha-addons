#!/usr/bin/env python3
"""Runs cloudflared/run.sh in a temp folder with a stand-in cloudflared: which routes the tunnel is started with, and what
happens to secrets left in /share/cloudflared.

  python3 .github/scripts/cloudflared_test.py [other run.sh]      (BASHIO=/path/to/bashio/lib/bashio: the real bashio)
"""
import json, os, re, shutil, subprocess, sys, tempfile
import yaml

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
RUN = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "cloudflared", "run.sh")
FAILS = []
ID = "11111111-1111-1111-1111-111111111111"
CRED = json.dumps({"TunnelID": ID, "TunnelSecret": "s"})
CRED2 = json.dumps({"TunnelID": ID.replace("1", "2"), "TunnelSecret": "other"})
OPTIONS = yaml.safe_load(open(os.path.join(ROOT, "cloudflared", "config.yaml"), encoding="utf-8"))["options"]
HOST = {"external_hostname": "ha.example.com"}

# Same shell options and the same query as bashio itself (lib/bashio, lib/config.sh)
STUB = r'''
set -o errexit -o errtrace -o nounset -o pipefail; shopt -s inherit_errexit
for l in info notice warning error fatal; do eval "bashio::log.$l() { echo \"${l^^} \$*\"; }"; done
bashio::config() {
    local r; r=$(jq -c -r "if (.$1 == null) then null elif (.$1 | type == \"string\") then .$1 // empty
        elif (.$1 | type == \"boolean\") then .$1 // false elif (.$1 | type == \"array\") then (if (.$1 == []) then empty else .$1[] end)
        elif (.$1 | type == \"object\") then (if (.$1 == {}) then empty else .$1 end) else .$1 end" "$BOX/options.json")
    if [ "$r" = null ]; then echo "${2:-null}"; else printf '%s' "$r"; fi
}
bashio::config.true() { [ "$(bashio::config "$1")" = true ]; }
bashio::config.has_value() { local v; v=$(bashio::config "$1"); [ "$v" != null ] && [ -n "$v" ]; }
'''
CF = r'''#!/bin/bash
case "$*" in
    *--version*) echo "cloudflared test" ;;
    *" run") echo "TUNNEL-STARTED $*" ;;
    "tunnel route dns "*) echo "DNS $*" >> "$BOX/dns" ;;
    *) echo "unexpected: $*"; exit 1 ;;
esac
'''


def check(name, ok, info=""):
    print(("  ok   " if ok else "  FAIL ") + name + ("" if ok else "\n" + str(info)[-1500:]))
    if not ok:
        FAILS.append(name)


class Box:
    def __init__(self, base):
        self.d = tempfile.mkdtemp(dir=base)
        for x in ("data", "share", "bin"):
            os.makedirs(os.path.join(self.d, x))
        src = open(RUN, encoding="utf-8").read().replace("/usr/bin/cloudflared", self.d + "/bin/cloudflared")
        src = re.sub(r'(?<![\w./}])/(data|share)(?=/)', self.d + r"/\1", src)
        real = os.environ.get("BASHIO")
        self.put("run.sh", ('function bashio::app.config() { cat "$BOX/options.json"; }\n' if real else STUB) + src)
        self.cmd = ["bash"] + ([real] if real else []) + [self.d + "/run.sh"]
        self.put("bin/cloudflared", CF)
        os.chmod(self.d + "/bin/cloudflared", 0o755)

    def put(self, rel, text):
        p = os.path.join(self.d, rel)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        open(p, "w", encoding="utf-8").write(text)

    def get(self, rel):
        p = os.path.join(self.d, rel)
        return open(p, encoding="utf-8").read() if os.path.isfile(p) else None

    def start(self, **options):
        self.put("options.json", json.dumps(dict(OPTIONS, **options)))
        r = subprocess.run(self.cmd, env=dict(os.environ, BOX=self.d, PATH=self.d + "/bin:" + os.environ["PATH"]),
                           stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=60)
        self.rc, self.out, self.up = r.returncode, r.stdout, "TUNNEL-STARTED" in r.stdout
        return self.up


CONF, CREDF, CERTF = "data/cloudflared/config.yml", "data/cloudflared/credentials.json", "data/cloudflared/home/.cloudflared/cert.pem"
OLD, OLDCERT = "share/cloudflared/credentials.json", "share/cloudflared/home/.cloudflared/cert.pem"


def main(base):
    print("Routes")
    b = Box(base)
    b.put(CREDF, CRED)
    b.put(CERTF, "cert")
    b.start(external_hostname="ha.example.com", additional_hosts=[
        {"hostname": "nas.example.com", "service": "https://192.0.2.1:5001", "no_tls_verify": True, "http_host_header": "nas"},
        {"hostname": "cam.example.com", "service": "http://192.0.2.2"}])
    check("tunnel started with the generated file", b.up and "--config " + b.d + "/" + CONF in b.out, b.out)
    check("routes", yaml.safe_load(b.get(CONF) or "") == {"tunnel": ID, "credentials-file": b.d + "/" + CREDF, "ingress": [
        {"hostname": "ha.example.com", "service": "http://homeassistant:8123"},
        {"hostname": "nas.example.com", "service": "https://192.0.2.1:5001", "originRequest": {"noTLSVerify": True, "httpHostHeader": "nas"}},
        {"hostname": "cam.example.com", "service": "http://192.0.2.2"}, {"service": "http_status:404"}]}, b.get(CONF))
    check("a DNS record for each hostname", [l.split()[-1] for l in (b.get("dns") or "").split("\n") if l] == ["ha.example.com", "nas.example.com", "cam.example.com"], b.get("dns"))
    b.start(additional_hosts=[{"hostname": "nas.example.com", "service": "http://192.0.2.1"}])
    check("one hostname removed: its route is gone", b.up and "ha.example.com" not in b.get(CONF), b.get(CONF))
    b.start()
    check("all hostnames removed: tunnel not started", not b.up and b.rc != 0, b.out)
    check("old routes deleted, the log says why", b.get(CONF) is None and "nothing to expose" in b.out and "DNS records" in b.out, b.out)
    check("tunnel credentials kept", b.get(CREDF) == CRED and b.get(CERTF) == "cert")
    check("hostname added again: starts", b.start(**HOST), b.out)
    os.makedirs(b.d + "/" + CONF + ".tmp")      # makes the write fail
    b.start(external_hostname="new.example.com")
    check("routes cannot be written: tunnel not started with the old ones", not b.up and "Could not write" in b.out, b.out)
    flags = ["--tag a=1", "--region us", "--token bad", "--label *"]
    b = Box(base)
    b.start(tunnel_token="tok", custom_flags=flags)
    check("custom_flags: each once, in order, no --token", re.search(r"49999 --tag a=1 --region us --label \* run", b.out), b.out)
    b.start(tunnel_token="tok", custom_flags=["--region=us"])
    check("custom_flags with one item", "49999 --region=us run" in b.out, b.out)
    b = Box(base)
    b.put(CREDF, "not json")
    b.start(**HOST)
    check("broken credentials file: clear message", not b.up and "not a valid tunnel credentials file" in b.out, b.out)

    for mode, opts in (("tunnel_token", {"tunnel_token": "tok"}), ("local", HOST)):
        print("Secrets in /share, %s mode" % mode)
        b = Box(base)
        b.put(OLD, CRED); b.put(OLDCERT, "cert"); b.put("share/cloudflared/home/.cloudflared/%s.json" % ID, CRED)
        b.start(**opts)
        check("moved to /data, folder gone", b.up and b.get(CREDF) == CRED and b.get(CERTF) == "cert" and not os.path.exists(b.d + "/share/cloudflared"), b.out)
        check("private there (600)", all(b.get(f) is not None and os.stat(os.path.join(b.d, f)).st_mode & 0o777 == 0o600 for f in (CREDF, CERTF)))
        b.put(OLD, CRED); b.put(OLDCERT, "cert")
        b.start(**opts)
        check("same files again: deleted", b.up and b.get(OLD) is None and b.get(OLDCERT) is None and b.out.count("Deleted") == 2, b.out)
        b.put(OLD, CRED2); b.put(OLDCERT, "another"); b.put("share/cloudflared/mine.txt", "x")
        b.start(**opts)
        warn = [l for l in b.out.split("\n") if "is not used by the add-on" in l]
        check("other files: kept, a warning for each, /data unchanged", b.up and len(warn) == 2 and (b.get(OLD), b.get(OLDCERT), b.get(CREDF), b.get(CERTF))
              == (CRED2, "another", CRED, "cert") and b.get("share/cloudflared/mine.txt") == "x", b.out)
        check("no secret or token in the log", not re.search(r'TunnelSecret|\btok\b', b.out), b.out)


if __name__ == "__main__":
    base = tempfile.mkdtemp(prefix="cf-test-")
    try:
        main(base)
    finally:
        shutil.rmtree(base, ignore_errors=True)
    print("CLOUDFLARED TEST " + ("FAILED: %d check(s)" % len(FAILS) if FAILS else "PASSED"))
    sys.exit(1 if FAILS else 0)
