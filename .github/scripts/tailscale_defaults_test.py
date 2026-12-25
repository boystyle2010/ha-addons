#!/usr/bin/env python3
"""The fallback values in tailscale/run.sh must be the defaults of tailscale/config.yaml (exit node, routes, SSH...)."""
import os, re, sys
import yaml

D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tailscale")
RUN = sys.argv[1] if len(sys.argv) > 1 else os.path.join(D, "run.sh")
# hostname: run.sh falls back to the name of the Home Assistant host
OTHER = {"hostname"}
options = yaml.safe_load(open(os.path.join(D, "config.yaml"), encoding="utf-8"))["options"]
found = re.findall(r"bashio::config '(\w+)' '([^']*)'", open(RUN, encoding="utf-8").read())
bad = 0
for key, fallback in found:
    want = options.get(key)
    want = str(want).lower() if isinstance(want, bool) else str(want)
    if key not in OTHER and fallback != want:
        print("  FAIL %s: run.sh falls back to '%s', config.yaml says '%s'" % (key, fallback, want))
        bad += 1
if len(found) < 10:
    print("  FAIL only %d fallback values found in run.sh" % len(found)); bad += 1
print("TAILSCALE DEFAULTS " + ("FAILED" if bad else "OK (%d values)" % len(found)))
sys.exit(1 if bad else 0)
