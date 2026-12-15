"""Check the effective runtime policy before reading any untrusted input."""
import os
from pathlib import Path
import shutil
import socket
import subprocess
import sys


def require(ok, feature):
    if not ok:
        sys.exit(f"Missing isolation: {feature}. Use secure-run.sh in an offline Linux VM.")


require(os.getuid() == os.getgid() == 1000, "nonroot user")
require(os.statvfs("/").f_flag & os.ST_RDONLY, "read only root")
require(socket.if_nameindex() == [(1, "lo")], "loopback only")
require(not Path("/var/run/docker.sock").exists(), "Docker socket isolation")
status = dict(line.split(":", 1) for line in Path("/proc/self/status").read_text().splitlines())
require(int(status["Seccomp"]) == 2 and int(status["NoNewPrivs"]) == 1, "seccomp and no new privileges")
require(int(status["CapBnd"], 16) == 0, "capability drop")
work = os.statvfs("/work")
require(work.f_flag & os.ST_NOEXEC and work.f_blocks * work.f_frsize <= 128 * 1024**2, "bounded workspace")
cg = Path("/sys/fs/cgroup")
require((cg / "pids.max").read_text().strip() == "64", "PID limit")
require((cg / "memory.max").read_text().strip() == str(512 * 1024**2), "memory limit")
quota, period = (cg / "cpu.max").read_text().split()
require(quota == period, "one CPU")

mode = sys.argv[1]
if mode == "tar":
    subprocess.run(["tar", "--extract", "--file=-", "--no-same-owner", "--no-same-permissions"], check=True)
    entry = "./main.ts"
    require(Path(entry).is_file() and not Path(entry).is_symlink(), "regular main.ts")
elif mode in {"js", "mjs", "cjs", "ts", "py"}:
    entry = "./main." + mode
    with open(entry, "xb") as target:
        shutil.copyfileobj(sys.stdin.buffer, target)
else:
    sys.exit("Unsupported input")

os.dup2(os.open("/dev/null", os.O_RDONLY), 0)
if mode == "py":
    os.execl("/usr/bin/python3", "python3", "-I", entry)
os.execl("/usr/local/bin/bun", "bun", entry)
