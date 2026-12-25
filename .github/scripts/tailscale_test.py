#!/usr/bin/env python3
"""Runs tailscale/run.sh in a temp folder with stand-ins for tailscaled, tailscale and nginx: start without a network, the
health monitor, and stopping while a command hangs. (The monitor's pause of 60 s is 1 s here.)

  python3 .github/scripts/tailscale_test.py [other run.sh]      (BASHIO=/path/to/bashio/lib/bashio: the real bashio)
"""
import json, os, re, shutil, signal, subprocess, sys, tempfile, time
import yaml

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
RUN = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "tailscale", "run.sh")
FAILS = []
OPTIONS = yaml.safe_load(open(os.path.join(ROOT, "tailscale", "config.yaml"), encoding="utf-8"))["options"]
STUB = r'''
set -o errexit -o errtrace -o nounset -o pipefail; shopt -s inherit_errexit
for l in info notice warning error fatal; do eval "bashio::log.$l() { echo \"${l^^} \$*\"; }"; done
bashio::config() {
    local r; r=$(jq -r "if (.$1 == null) then null elif (.$1 | type == \"array\") then .$1[] else .$1 end" "$BOX/options.json")
    if [ "$r" = null ]; then echo "${2:-null}"; else printf '%s' "$r"; fi
}
bashio::config.true() { [ "$(bashio::config "$1")" = true ]; }
bashio::config.has_value() { local v; v=$(bashio::config "$1"); [ "$v" != null ] && [ -n "$v" ]; }
bashio::var.true() { [ "$1" = true ]; }; bashio::var.false() { [ "$1" = false ]; }; bashio::var.is_empty() { [ -z "$1" ]; }
'''
BIN = {
    "tailscaled": '''exec python3 -c "import socket,time; s=socket.socket(socket.AF_UNIX); s.bind('$BOX/s/tailscaled.sock'); time.sleep(300)"''',
    "nginx": "exec sleep 300",
    "ethtool": 'echo "$*" >> "$BOX/ethtool"',
    "ip": 'if [ -s "$BOX/route" ]; then cat "$BOX/route"; else exit 2; fi',
    "tailscale": r'''shift
echo "$*" >> "$BOX/calls"
case "$1" in
    status) s=$(cat "$BOX/state"); [ "$s" != fail ] || exit 1; echo "{\"BackendState\": \"$s\"}" ;;
    up|serve|funnel) if [ "$2" != reset ] && [ -e "$BOX/hang" ]; then exec sleep 300; fi ;;
    web) exec sleep 300 ;;
esac''',
}


def check(name, ok, info=""):
    print(("  ok   " if ok else "  FAIL ") + name + ("" if ok else "\n" + str(info)[-1500:]))
    if not ok:
        FAILS.append(name)


class Box:
    def __init__(self, base, state="Running", route="8.8.8.8 via 192.0.2.1 dev eth7 src 192.0.2.5 uid 0", hang=False, **options):
        self.d = d = tempfile.mkdtemp(dir=base)
        for x in ("data", "bin", "s", "etc/nginx/http.d", "run"):
            os.makedirs(os.path.join(d, x))
        src = open(RUN, encoding="utf-8").read().replace("/var/run/tailscale", d + "/s").replace("run_wait sleep 60", "run_wait sleep 1").replace("sleep 60 &", "sleep 1 &")
        src = re.sub(r"(?<![\w./}:0-9])/(data|run|etc/nginx)(?=/)", d + r"/\1", src)
        real = os.environ.get("BASHIO")
        self.put("run.sh", ('function bashio::app.config() { cat "$BOX/options.json"; }\n' if real else STUB) + src)
        for n, body in BIN.items():
            self.put("bin/" + n, "#!/bin/bash\n" + body + "\n")
            os.chmod(d + "/bin/" + n, 0o755)
        self.put("options.json", json.dumps({k: v for k, v in dict(OPTIONS, **options).items() if v != "ABSENT"}))
        self.put("state", state)
        self.put("route", route)
        if hang:
            self.put("hang", "")
        self.p = subprocess.Popen(["bash"] + ([real] if real else []) + [d + "/run.sh"], stdin=subprocess.DEVNULL, stdout=open(d + "/out", "w"),
                                  stderr=subprocess.STDOUT, env=dict(os.environ, BOX=d, PATH=d + "/bin:" + os.environ["PATH"]), start_new_session=True)

    def put(self, rel, text):
        open(os.path.join(self.d, rel), "w", encoding="utf-8").write(text)

    def get(self, rel):
        p = os.path.join(self.d, rel)
        return open(p, encoding="utf-8").read() if os.path.exists(p) else ""

    def until(self, cond, seconds=8):
        end = time.time() + seconds
        while time.time() < end and not cond():
            time.sleep(0.05)
        return cond()

    def calls(self, start):
        return [l for l in self.get("calls").split("\n") if l.startswith(start)]

    def stop(self, times=1):
        """TERM; returns the seconds until the end and what is still running."""
        t = time.time()
        for _ in range(times):
            if self.p.poll() is None:
                self.p.send_signal(signal.SIGTERM)
            time.sleep(0.05)
        try:
            self.p.wait(6)
        except subprocess.TimeoutExpired:
            pass
        t = time.time() - t
        time.sleep(0.2)
        left = subprocess.run(["pgrep", "-a", "-r", "R,S,D", "-s", str(self.p.pid)], capture_output=True, text=True).stdout
        try:
            os.killpg(self.p.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass
        self.p.wait()
        return t, left


def main(base):
    b = Box(base, advertise_exit_node="ABSENT")
    check("connected: features applied once", b.until(lambda: len(b.calls("status")) >= 3) and len(b.calls("serve reset")) == 1, b.get("out"))
    check("UDP GRO set on the device of the route", b.get("ethtool").startswith("-K eth7 "), b.get("ethtool"))
    check("exit node not advertised when the option is missing", b.calls("up ") and "exit-node" not in b.get("calls"), b.get("calls"))
    t, left = b.stop()
    check("TERM: stops at once, nothing left", t < 2 and not left, (t, left))

    b = Box(base, route="8.8.8.8 dev eth8 src 192.0.2.5 uid 0")
    check("route without a gateway: right device", b.until(lambda: b.get("ethtool").startswith("-K eth8 ")), b.get("ethtool"))
    b.stop()

    b = Box(base, route="")
    check("no network at start: still starts", b.until(lambda: b.calls("up ")) and b.p.poll() is None, b.get("out"))
    b.stop()

    b = Box(base, state="fail")
    b.until(lambda: b.p.poll() is not None, 10)
    out = b.get("out")
    check("status fails: 3 tries, then ends with a message", b.p.poll() == 1 and all("%d/3" % n in out for n in (1, 2, 3)) and len(b.calls("up ")) == 4, out)
    b.stop()

    b = Box(base, state="fail")
    b.until(lambda: "1/3" in b.get("out"))
    b.put("state", "Running")
    check("answers again after a failure: goes on", b.until(lambda: b.calls("serve reset")) and b.p.poll() is None, b.get("out"))
    b.stop()

    for name, opts, wait in (("'up' hangs in the health monitor", dict(state="Stopped"), lambda b: len(b.calls("up ")) >= 2),
                             ("'funnel' waits for approval", dict(share_homeassistant="funnel"), lambda b: b.calls("funnel "))):
        for times in (1, 3):
            b = Box(base, hang=True, **opts)
            ready = b.until(lambda: wait(b))
            t, left = b.stop(times)
            check("%s, TERM x%d: stops at once, cleanup once, nothing left" % (name, times),
                  ready and t < 2 and not left and b.get("out").count("Đang dừng tiến trình") == 1, (ready, t, left, b.get("out")))


if __name__ == "__main__":
    base = tempfile.mkdtemp(prefix="ts-")
    try:
        main(base)
    finally:
        shutil.rmtree(base, ignore_errors=True)
    print("TAILSCALE TEST " + ("FAILED: %d check(s)" % len(FAILS) if FAILS else "PASSED"))
    sys.exit(1 if FAILS else 0)
