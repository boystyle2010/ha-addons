#!/usr/bin/env python3
"""The download step of the cloudflared and tailscale Dockerfiles with stand-ins for curl and apk: only a file with the right
SHA-256 gets through. And cloudflared_sha.py, which finds the checksums of a new release.

  python3 .github/scripts/checksum_test.py [folder with other Dockerfiles]
"""
import hashlib, io, json, os, re, shutil, subprocess, sys, tarfile, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "..")
FAILS = []
CURL = r'''#!/bin/bash
while [ $# -gt 0 ]; do case "$1" in -o) out=$2; shift ;; http*) url=$1 ;; esac; shift; done
case "$url" in
    *.sha256) [ -e "$BOX/sum" ] || exit 22; cat "$BOX/sum" ;;
    *api.github.com*) exit 22 ;;
    *) cp "$BOX/file" "$out" ;;
esac
'''


def check(name, ok, info=""):
    print(("  ok   " if ok else "  FAIL ") + name + ("" if ok else "\n" + str(info)[-1500:]))
    if not ok:
        FAILS.append(name)


def build(addon, arch, data, args={}, sum_file=None):
    """Runs the RUN step that downloads the program: (exit code, program installed, output)"""
    text = open(os.path.join(ROOT, addon, "Dockerfile"), encoding="utf-8").read()
    env = dict(re.findall(r"^ARG (\w+)=(\S+)", text, re.M), TARGETARCH=arch)
    env.update(args)
    step = next(s for s in re.findall(r"^RUN ((?:.*\\\n)*.*)", text, re.M) if "curl -f" in s)
    box = tempfile.mkdtemp()
    try:
        for d in ("bin", "tmp", "usr/bin"):
            os.makedirs(os.path.join(box, d))
        for n, t in (("curl", CURL), ("apk", "#!/bin/sh\n")):
            open(box + "/bin/" + n, "w").write(t)
            os.chmod(box + "/bin/" + n, 0o755)
        open(box + "/file", "wb").write(data)
        if sum_file is not None:
            open(box + "/sum", "w").write(sum_file)
        step = re.sub(r"(?<![\w./}])/(tmp|usr/bin)(?=[/ ])", box + r"/\1", step)
        p = subprocess.run(["sh", "-c", step], env=dict(os.environ, BOX=box, PATH=box + "/bin:" + os.environ["PATH"], **env), capture_output=True, text=True)
        prog = box + "/usr/bin/" + ("cloudflared" if addon == "cloudflared" else "tailscaled")
        return p.returncode, os.path.exists(prog) and os.access(prog, os.X_OK), p.stdout + p.stderr
    finally:
        shutil.rmtree(box)


def sha(b):
    return hashlib.sha256(b).hexdigest()


def tgz(arch):
    out = io.BytesIO()
    with tarfile.open(fileobj=out, mode="w:gz") as t:
        for n in ("tailscale", "tailscaled"):
            i = tarfile.TarInfo("tailscale_1.2.3_%s/%s" % (arch, n))
            i.size = 2
            t.addfile(i, io.BytesIO(b"ok"))
    return out.getvalue()


for arch in ("arm64", "amd64"):
    A = {"CLOUDFLARED_SHA256_ARM64": sha(b"arm64"), "CLOUDFLARED_SHA256_AMD64": sha(b"amd64")}
    r = build("cloudflared", arch, arch.encode(), A)
    check("cloudflared %s: right file" % arch, r[0] == 0 and r[1], r)
    r = build("cloudflared", arch, b"something else", A)
    check("cloudflared %s: another file stops the build" % arch, r[0] != 0, r)
    r = build("cloudflared", arch, arch.encode(), {k: "" for k in A})
    check("cloudflared %s: no checksum stops the build" % arch, r[0] != 0, r)
    V = {"TAILSCALE_VERSION": "v1.2.3"}
    f = tgz(arch)
    r = build("tailscale", arch, f, V, sha(f) + "\n")
    check("tailscale %s: right file" % arch, r[0] == 0 and r[1], r)
    for name, s in (("another file", sha(b"x")), ("no checksum file", None), ("an error page instead of the checksum", "<html>not found</html>")):
        r = build("tailscale", arch, f, V, s)
        check("tailscale %s: %s stops the build" % (arch, name), r[0] != 0, r)

a, b = sha(b"a"), sha(b"b")
NOTES = "### SHA256 Checksums:\n```\ncloudflared-linux-amd64: %s\ncloudflared-linux-amd64.deb: %s\ncloudflared-linux-arm64: %s\ncloudflared-fips-linux-amd64: %s\n```\n" % (b, a, a, a)
ASSETS = [{"name": "cloudflared-linux-arm64", "digest": "sha256:" + a}, {"name": "cloudflared-linux-amd64", "digest": "sha256:" + b}, {"name": "cloudflared-linux-arm", "digest": "sha256:" + b}]
for name, rel, want in (("GitHub's digest", {"assets": ASSETS, "body": None}, a + " " + b), ("release notes", {"assets": [{"name": "cloudflared-linux-arm64", "digest": None}], "body": NOTES.replace("\n", "\r\n")}, a + " " + b),
                        ("both, the same", {"assets": ASSETS, "body": NOTES}, a + " " + b), ("both, different", {"assets": ASSETS, "body": NOTES.replace(b, a)}, ""),
                        ("one architecture missing", {"assets": ASSETS[:1]}, "")):
    p = subprocess.run([sys.executable, HERE + "/cloudflared_sha.py"], input=json.dumps(rel), capture_output=True, text=True)
    check("checksums of a release: " + name, p.stdout.strip() == want and (p.returncode == 0) == bool(want), p)

print("CHECKSUM TEST " + ("FAILED: %d check(s)" % len(FAILS) if FAILS else "PASSED"))
sys.exit(1 if FAILS else 0)
