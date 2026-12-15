#!/usr/bin/env bash
# Run inside a disposable offline Linux VM. Supply only data, never a host command.
set -euo pipefail
image=ghcr.io/mentasuave01/devcontainer-bun:latest-secure
if [[ $# != 1 || ! -f "$1" || -L "$1" ]]; then
  echo 'Usage: bash secure-run.sh FILE.{js,mjs,cjs,ts,py,tar}' >&2
  exit 64
fi
case "$1" in
  *.js|*.mjs|*.cjs|*.ts|*.py) mode=${1##*.} ;;
  *.tar) mode=tar ;;
  *) echo 'Unsupported file type' >&2; exit 64 ;;
esac
command -v timeout >/dev/null
# Avoid user contexts, automatic proxy credentials and remote daemons.
config=$(mktemp -d)
client=(docker --config "$config" --host unix:///var/run/docker.sock)
cid=
cleanup() {
  if [[ -n "$cid" ]]; then
    "${client[@]}" rm -f -v "$cid" >/dev/null || echo 'Cleanup failed. Destroy the VM.' >&2
  fi
  rmdir "$config" || true
}
trap cleanup EXIT
trap 'exit 130' INT TERM HUP
cid=$("${client[@]}" create --pull never -i --init \
  --user 1000:1000 --network none --ipc private --read-only \
  --cap-drop ALL --security-opt no-new-privileges=true \
  --memory 512m --memory-swap 512m --cpus 1 --pids-limit 64 \
  --ulimit nofile=256:256 --ulimit core=0:0 --log-driver none \
  --tmpfs /work:rw,noexec,nosuid,nodev,size=128m,uid=1000,gid=1000,mode=0700 \
  --workdir /work --entrypoint /bin/sh "$image" -ec '
    umask 077
    case "$1" in
      tar)
        tar --extract --file=- --no-same-owner --no-same-permissions
        test -f ./main.ts
        exec bun ./main.ts </dev/null ;;
      py) cat >main.py; exec python3 -I main.py </dev/null ;;
      *) cat >"main.$1"; exec bun "./main.$1" </dev/null ;;
    esac
  ' sandbox "$mode")
# Bound terminal output and discard control characters. Never evaluate output.
timeout -k 2s 30s "${client[@]}" start -ai "$cid" <"$1" 2>&1 |
  head -c 65536 | LC_ALL=C tr -cd '\011\012\040-\176'
status=$("${client[@]}" inspect -f '{{.State.ExitCode}}' "$cid")
exit "$status"
