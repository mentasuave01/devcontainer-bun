#!/usr/bin/env bash
set -euo pipefail
d=$(mktemp -d)
cat >"$d/check.py" <<'PY'
import os, pathlib, socket
P = pathlib.Path
assert os.getuid() == os.getgid() == 1000
assert socket.if_nameindex() == [(1, 'lo')]
assert not P('/var/run/docker.sock').exists()
assert not {'SSH_AUTH_SOCK','GH_TOKEN','GITHUB_TOKEN','HTTPS_PROXY','SAMPLE_SECRET'} & os.environ.keys()
status = dict(line.split(':',1) for line in P('/proc/self/status').read_text().splitlines())
assert all(int(status[k],16)==0 for k in ('CapEff','CapBnd','CapPrm'))
assert int(status['NoNewPrivs']) == 1 and int(status['Seccomp']) == 2
assert os.statvfs('/').f_flag & os.ST_RDONLY
assert os.statvfs('/work').f_flag & os.ST_NOEXEC
assert P('/sys/fs/cgroup/pids.max').read_text().strip() == '64'
assert P('/sys/fs/cgroup/memory.max').read_text().strip() == str(512*1024**2)
assert not P('/work/marker').exists()
P('/work/marker').touch()
print('isolated')
PY
export SAMPLE_SECRET=do-not-forward
for i in 1 2; do
  bash secure-run.sh "$d/check.py" | grep -Fx isolated
done
echo 'const msg: string = "ok"; console.log(msg)' > "$d/main.ts"
bash secure-run.sh "$d/main.ts" | grep -Fx ok
tar -C "$d" -cf "$d/sample.tar" main.ts
bash secure-run.sh "$d/sample.tar" | grep -Fx ok
echo 'process.exit(17)' > "$d/fail.js"
rc=0
bash secure-run.sh "$d/fail.js" || rc=$?
test "$rc" = 17
echo 'print(chr(27) + "sample")' > "$d/control.py"
bash secure-run.sh "$d/control.py" | grep -Fx sample
echo 'import time; time.sleep(60)' > "$d/sleep.py"
rc=0
bash secure-run.sh "$d/sleep.py" || rc=$?
test "$rc" = 124
test -z "$(docker ps -aq --filter ancestor=ghcr.io/mentasuave01/devcontainer-bun:latest-secure)"
