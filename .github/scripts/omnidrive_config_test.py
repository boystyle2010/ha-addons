#!/usr/bin/env python3
"""Runs the whole omnidrive_pro/run.sh in a temp folder (stand-ins for bashio, omnidrive and the services) and checks the
files it writes: links at the root, smb.conf, sshd_config, vsftpd.conf. Then a real smbd with that smb.conf (as root, with
samba + smbclient installed; REQUIRE_SMBD=1 makes a missing smbd an error).

  sudo python3 .github/scripts/omnidrive_config_test.py [other run.sh]
"""
import glob, json, os, re, shutil, signal, subprocess, sys, tempfile, time
import yaml

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
RUN = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "omnidrive_pro", "run.sh")
FAILS = []

BASHIO = r'''
# bashio itself runs scripts with these options
set -o errexit -o errtrace -o nounset -o pipefail
bashio::log.info() { echo "INFO $*"; }; bashio::log.warning() { echo "WARN $*"; }
bashio::exit.nok() { echo "FATAL $*"; exit 1; }
bashio::app.version() { echo 0.0.0; }; bashio::app.port() { [ -z "${T_CLOSED:-}" ] || ! [[ "$1" =~ ^(${T_CLOSED})/tcp$ ]] || return 0; echo "${1%/*}"; }
bashio::var.true() { [ "$1" = true ]; }
bashio::config() { jq -r ".$1" "$BOX/data/options.json"; }
'''
OMNI = r'''#!/bin/bash
case "$1" in
    users) printf '%s\n' "$T_ADMINS" > "$BOX/data/wpro/admin_users.txt"; printf '%s\n' "$T_ALL" > "$BOX/data/wpro/all_users.txt" ;;
    api) case "$*" in *-check*) ;; *) exec sleep 60 ;; esac ;;
    -h) ;;
    *) case "$*" in *-check*) ;; *) echo WEB-STARTED; exec sleep 60 ;; esac ;;
esac
'''
OPTIONS = {"unified_root": True, "smb_enabled": True, "sftp_enabled": True, "ftp_enabled": True, "ssl": False, "certfile": "f.pem",
           "keyfile": "k.pem", "max_upload_size": "0", "fancy_ui": True, "show_dotfiles": True, "log_level": "info", "root_access": False,
           "enable_terminal": True, "lock_root": True, "lan_ip": "192.0.2.5", "public_url": "", "ftp_pasv_address": "", "ftp_tls": "off",
           "trusted_proxies": "none", "share_zip_max_mb": 10, "users": []}


def check(name, ok, info=""):
    print(("  ok   " if ok else "  FAIL ") + name + ("" if ok else "\n" + str(info)[-1500:]))
    if not ok:
        FAILS.append(name)


def read(p):
    try:
        return open(p, encoding="utf-8").read()
    except FileNotFoundError:
        return ""


def sections(conf):
    out, cur = {}, None
    for line in conf.split("\n"):
        m = re.match(r"\[(.*)\]$", line)
        if m:
            cur = m.group(1)
            out.setdefault(cur, []).append({})
        elif " = " in line and cur is not None:
            k, v = line.strip().split(" = ", 1)
            out[cur][-1][k] = v
    return out


class Box:
    def __init__(self, base):
        self.d = tempfile.mkdtemp(dir=base)
        for x in ("data", "bin", "usr/local/bin", "var/lib/samba/private", "etc/ssh", "run", "tmp", "disk/media", "disk/private"):
            os.makedirs(os.path.join(self.d, x))
        src = open(RUN, encoding="utf-8").read()
        src = re.sub(r"(?<![\w./}*-])/(data|var|etc|run|ssl|tmp|usr/local/bin|usr/sbin)(?=/)", self.d + r"/\1", src)
        left = [l for l in src.split("\n")[1:] if re.search(r"(?<![\w./}*-])/(data|var|etc|run|ssl|tmp|usr/(local/bin|sbin))/", l.replace(self.d, "BOX"))]
        if left:
            sys.exit("paths outside the test folder left in run.sh: %s" % left)
        self.write("run.sh", BASHIO + src)
        self.write("usr/local/bin/omnidrive", OMNI, True)
        os.makedirs(os.path.join(self.d, "usr/sbin"))
        for n in ("smbd", "vsftpd", "../usr/sbin/sshd"):
            self.write("bin/" + n, "#!/bin/bash\nexec sleep 60\n", True)
        for n in ("addgroup", "pdbedit", "ssh-keygen", "git", "curl", "smbcontrol", "smbstatus"):
            self.write("bin/" + n, "#!/bin/bash\nexit 0\n", True)

    def write(self, rel, text, x=False):
        p = os.path.join(self.d, rel)
        open(p, "w", encoding="utf-8").write(text)
        if x:
            os.chmod(p, 0o755)

    def start(self, shares, admins="admin", everyone="admin alice", closed=""):
        """Runs run.sh until the web server starts or it gives up; returns (web server started, output)."""
        self.write("data/options.json", json.dumps(dict(OPTIONS, shares=shares)))
        log = os.path.join(self.d, "out")
        env = dict(os.environ, BOX=self.d, T_ADMINS=admins, T_ALL=everyone, T_CLOSED=closed, SUPERVISOR_TOKEN="x", PATH=self.d + "/bin:" + os.environ["PATH"])
        with open(log, "w") as f:
            p = subprocess.Popen(["bash", self.d + "/run.sh"], stdin=subprocess.DEVNULL, stdout=f, stderr=f, env=env, start_new_session=True)
        for _ in range(300):
            if p.poll() is not None or "WEB-STARTED" in read(log):
                break
            time.sleep(0.05)
        up = p.poll() is None and "WEB-STARTED" in read(log)
        try:
            os.killpg(p.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass
        p.wait()
        return up, read(log)

    def links(self):
        return {n: os.readlink(os.path.join(self.d, "var/webdav_root", n)) for n in os.listdir(os.path.join(self.d, "var/webdav_root"))}

    def smb(self):
        return read(self.d + "/etc/samba/smb.conf")

    def regenerate(self):
        """What the API runs after a change in Settings -> Shared folders."""
        subprocess.run([self.d + "/usr/local/bin/wpro_smbconf.sh"], env=dict(os.environ, PATH=self.d + "/bin:" + os.environ["PATH"]), check=True)
        return self.smb()


def main(base):
    b = Box(base)
    os.makedirs(b.d + "/etc/samba")
    media, private = b.d + "/disk/media", b.d + "/disk/private"
    good = [{"name": "media", "path": media, "read_only": True, "allowed_users": []},
            {"name": "private", "path": private, "read_only": False, "allowed_users": [], "admin_only": True},
            {"name": "bobs", "path": private, "read_only": False, "allowed_users": ["bob", ""]},
            {"name": "off", "path": media, "read_only": False, "allowed_users": [], "enabled": False}]

    print("Normal configuration")
    up, out = b.start(good)
    check("starts", up, out)
    check("links at the root", b.links() == {"media": media, "private": private, "bobs": private}, b.links())
    conf, s = b.smb(), sections(b.smb())
    check("sections", list(s) == ["global", "OmniDrive", "media", "private", "bobs"] and all(len(x) == 1 for x in s.values()), list(s))
    check("wide links: off, on only in [OmniDrive] (admins)", s["global"][0].get("wide links") == "no" and conf.count("wide links = yes") == 1
          and s["OmniDrive"][0].get("wide links") == "yes" and s["OmniDrive"][0].get("valid users") == "admin", conf)
    check("valid users / writable", (s["media"][0]["valid users"], s["media"][0]["writable"], s["private"][0]["valid users"], s["bobs"][0]["valid users"])
          == ("admin alice", "no", "admin", "admin bob"), conf)
    check("SFTP: admins only", re.findall(r"^AllowUsers (.*)$", read(b.d + "/etc/ssh/sshd_config"), flags=re.M) == ["admin"])
    ftp = read(b.d + "/etc/vsftpd/vsftpd.conf")
    check("FTP: admins only", "userlist_deny=NO\n" in ftp and "anonymous_enable=NO\n" in ftp and read(b.d + "/etc/vsftpd/allowed_users") == "admin\n", ftp)
    check("no warning about shares", "NOT SERVED" not in out, out)
    pasv = lambda: tuple(re.findall(r"^pasv_m\w+_port=(\d+)$", read(b.d + "/etc/vsftpd/vsftpd.conf"), flags=re.M))
    check("FTP: ten data ports", pasv() == ("21000", "21009") and "data ports" not in out, (pasv(), out))
    ports = yaml.safe_load(open(os.path.join(ROOT, "omnidrive_pro", "config.yaml"), encoding="utf-8"))
    names = [yaml.safe_load(open(f, encoding="utf-8"))["network"] for f in glob.glob(ROOT + "/omnidrive_pro/translations/*.yaml")]
    check("FTP: the same ports in config.yaml and the translations", [ports["ports"].get("%d/tcp" % p) for p in range(21000, 21011)] == list(range(21000, 21010)) + [None]
          and all(set(n) == set(ports["ports"]) for n in names + [ports["ports_description"]]), names)
    for name, closed, last in (("old network settings, 21003-21009 closed", "2100[3-9]", "21002"), ("a gap in the middle", "21005", "21004"), ("nothing known about the ports", "2100.", "21002")):
        up, out = b.start(good, closed=closed)
        check("FTP: %s: 21000-%s and a warning" % (name, last), up and pasv() == ("21000", last) and "WARN FTP:" in out, (pasv(), out))
    b.start(good)
    if shutil.which("testparm"):
        r = subprocess.run(["testparm", "-s", "--suppress-prompt", b.d + "/etc/samba/smb.conf"], capture_output=True, text=True)
        check("testparm accepts smb.conf", r.returncode == 0, r.stderr)

    print("Names / paths that cannot be shared")
    bad = [("omnidrive", "reserved"), (" OmniDrive ", "reserved"), ("global", "reserved"), ("Homes", "reserved"), ("printers", "reserved"),
           ("MEDIA", "same name"), ("", "name is empty"), (None, "name is empty"), ("x]\n[OmniDrive", "name is empty")]
    entries = [{"name": n, "path": media, "read_only": False, "allowed_users": []} for n, _ in bad]
    entries += [{"name": "nopath", "path": "", "read_only": False}, {"name": "nullpath", "path": None}, {"name": "relative", "path": "media"}]
    up, out = b.start(good + entries)
    skipped = [l for l in out.split("\n") if "SHARE NOT SERVED" in l]
    check("starts, one warning for each", up and len(skipped) == len(entries), out)
    check("the warning names the share, the reason and the place", all(w in l and "Configuration tab" in l for l, (_, w) in zip(skipped, bad))
          and '"omnidrive"' in (skipped or [""])[0], out)
    check("smb.conf as without them", b.smb() == conf, b.smb())
    check("links as without them", b.links() == {"media": media, "private": private, "bobs": private}, b.links())
    check("smb.conf written again by the API: the same", b.regenerate() == conf, b.smb())

    print("A real folder where the link should go")
    os.makedirs(b.d + "/var/webdav_root/extra")
    up, out = b.start(good + [{"name": "extra", "path": media, "read_only": False}])
    check("starts, warns, nothing put inside it", up and "Share 'extra'" in out and os.listdir(b.d + "/var/webdav_root/extra") == [], out)

    print("No admin")
    write_admins = lambda t: b.write("data/wpro/admin_users.txt", t)
    b.start(good)
    write_admins("\n")
    s = sections(b.regenerate())
    check("list empty while running: no share is opened to everyone", list(s) == ["global", "media", "bobs"] and all(x[0].get("valid users") for k, x in s.items() if k != "global"), b.smb())
    n = Box(base)
    up, out = n.start(good, admins="", everyone="alice")
    check("refuses to start and says where to add one", not up and "FATAL No admin account" in out and "Configuration tab" in out, out)
    check("no service configured", not glob.glob(n.d + "/etc/s*/*conf*") and not os.path.exists(n.d + "/etc/vsftpd"), glob.glob(n.d + "/etc/*/*"))

    real_smbd(b, good, entries, media, private)


def real_smbd(b, good, entries, media, private):
    if os.geteuid() or not all(shutil.which(x) for x in ("smbd", "smbclient", "smbpasswd")):
        print("  --   real smbd: skipped (needs root + samba + smbclient)")
        if os.environ.get("REQUIRE_SMBD"):
            FAILS.append("real smbd")
        return
    print("Real smbd")
    open(media + "/in.txt", "w").write("inside")
    open(private + "/secret.txt", "w").write("topsecret")
    os.symlink(private, media + "/out")
    b.start(entries[:1] + good)
    d, port, made = b.d + "/smbd", "18446", []
    for x in "plsc":
        os.makedirs(os.path.join(d, x))
    os.makedirs("/run/samba", exist_ok=True)
    own = ("[global]\n private dir = {0}/p\n lock directory = {0}/l\n state directory = {0}/s\n cache directory = {0}/c\n pid directory = {0}/l\n"
           " smb ports = {1}\n bind interfaces only = yes\n interfaces = lo\n log file = {0}/log\n").format(d, port)
    # The Apple modules need xattr support, which a temp folder may not have
    open(d + "/smb.conf", "w").write(re.sub(r"^ +(vfs objects|fruit:).*\n", "", b.smb(), flags=re.M).replace("[global]\n", own, 1))
    srv = None
    try:
        for u in ("admin", "alice"):
            if subprocess.run(["id", u], capture_output=True).returncode:
                subprocess.run(["useradd", "-M", "-N", u], check=True)
                made.append(u)
            subprocess.run(["smbpasswd", "-c", d + "/smb.conf", "-a", "-s", u], input="pw12345\npw12345\n", text=True, capture_output=True, check=True)
        srv = subprocess.Popen(["smbd", "-s", d + "/smb.conf", "--foreground", "--no-process-group"], stdin=subprocess.DEVNULL,
                               stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)

        def smb(user, share, cmd):
            r = subprocess.run(["smbclient", "//127.0.0.1/" + share, "-p", port, "-U", user + "%pw12345", "-c", cmd],
                               stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=20)
            return r.stdout + r.stderr
        for _ in range(50):
            out = smb("alice", "media", "get in.txt -")
            if "inside" in out:
                break
            time.sleep(0.1)
        check("alice reads a file in media", "inside" in out, out)
        for share, cmd in (("media", "get out/secret.txt -"), ("OmniDrive", "get out/secret.txt -"), ("OmniDrive", "ls"), ("private", "get secret.txt -")):
            out = smb("alice", share, cmd)
            check("alice: %s in %s refused" % (cmd, share), "NT_STATUS" in out and "topsecret" not in out, out)
        out = smb("admin", "OmniDrive", "get private/secret.txt -")
        check("admin: OmniDrive still opens every share", "topsecret" in out, out)
    finally:
        if srv:
            srv.terminate()
            srv.wait(10)
        for u in made:
            subprocess.run(["userdel", u], capture_output=True)


if __name__ == "__main__":
    base = tempfile.mkdtemp(prefix="odp-cfg-")
    os.chmod(base, 0o755)
    try:
        main(base)
    finally:
        shutil.rmtree(base, ignore_errors=True)
    print("CONFIG TEST " + ("FAILED: %d check(s)" % len(FAILS) if FAILS else "PASSED"))
    sys.exit(1 if FAILS else 0)
