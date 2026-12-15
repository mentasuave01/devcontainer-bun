# Offline runner for suspicious scripts

**Use a fresh, disposable Linux VM for each sample.** Containers share the guest kernel. A vulnerability in Docker or the kernel could let a program escape the container. Treat the entire VM, including any output, as compromised after a run.

## Prepare the VM before introducing a sample

Use a fully patched Linux VM with Docker Engine, cgroup v2, the default seccomp profile, Bash and GNU coreutils. The launcher uses the local Docker socket at `/var/run/docker.sock` from the VM only. It does not mount that socket in the container. Use a clean VM without credentials, private data, mounted host directories, clipboard sharing, SSH forwarding or other workloads.

From a trusted directory in the VM, download the launcher and image while the VM still has network access.

```sh
curl -fsSLo secure-run.sh https://raw.githubusercontent.com/mentasuave01/devcontainer-bun/main/secure-run.sh
docker pull ghcr.io/mentasuave01/devcontainer-bun:latest-secure
```

For a versioned launcher from a GitHub release, pull the matching image tag shown on its `image=` line instead. For a local build from a trusted checkout, use `docker build --target secure -t ghcr.io/mentasuave01/devcontainer-bun:latest-secure .devcontainer`.

## Run offline

1. Disconnect the VM's network adapter in the hypervisor. Keep it disconnected.
2. Introduce only the sample using read only media. Keep the trusted launcher separate. Never use a launcher, Dockerfile, Compose file or editor configuration from the sample.
3. Run one file from the trusted directory. For example, first test a clean VM with this harmless script.

```sh
printf '%s\n' 'console.log("offline test")' > example.ts
bash secure-run.sh example.ts
```

The runner accepts a regular `.js`, `.mjs`, `.cjs`, `.ts` or `.py` file, or an uncompressed `.tar` containing a top level `main.ts`. Archives are extracted inside the restricted container. Dependencies must already be present. There is no online installation step. Python runs in isolated mode. Native modules and software requiring executable temporary files may fail.

4. Destroy the VM after use, including if a run fails or times out. Keep the output inside the VM. Never follow instructions printed by a sample.

## What the launcher restricts

The launcher streams input over standard input. It supplies no host mounts, forwarded credentials or interactive terminal. It uses a nonroot account, loopback networking only, no Linux capabilities, no new privileges, a read only root filesystem and a 128 MiB temporary workspace with execution disabled. The runtime checks key settings before reading input.

Limits are one CPU, 512 MiB of memory, 64 processes or threads and 30 seconds of attached runtime. Output is filtered to printable ASCII, tabs and line feeds and limited to the first 64 KiB. Excess output can terminate the run. The launcher requests forced removal on exit. A host crash or forced termination can interrupt cleanup.

A successful run does not establish that the sample is safe. This profile does not detect malware, support arbitrary native executables or guarantee containment. See [Docker security](https://docs.docker.com/engine/security/) for isolation limits.
