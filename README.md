# Bun dev container

[![Publish images](https://github.com/mentasuave01/devcontainer-bun/actions/workflows/build.yaml/badge.svg)](https://github.com/mentasuave01/devcontainer-bun/actions/workflows/build.yaml)

[Latest release](https://github.com/mentasuave01/devcontainer-bun/releases/latest) · [Download Compose for the latest release](https://github.com/mentasuave01/devcontainer-bun/releases/latest/download/compose-dev.yaml)

> **Suspicious code?** Use the [offline runner in a disposable Linux VM](SECURE.md). The standard Compose file shares the Docker socket. The VS Code workflow and commands below are for trusted projects.

Run the current full image in your project directory. Use `latest-slim` to skip the compiler toolchain.

```sh
docker run --pull=always --rm -it -v "$PWD:/workspace" -w /workspace ghcr.io/mentasuave01/devcontainer-bun:latest bash
```

## VS Code

Open the repository in VS Code with Docker and the [Dev Containers extension](https://code.visualstudio.com/docs/devcontainers/containers) installed. Run **Dev Containers: Reopen in Container**. To use this setup in another project, copy the `.devcontainer` directory into its root.

## Choose an image

The full and slim targets include Bun, bunx, Node.js LTS, nvm, Python 3, Git, SSH and curl. They support Linux on AMD64 and ARM64.

| Docker target | Use it when | Release tag |
| --- | --- | --- |
| `full` (default) | Dependencies need a C or C++ compiler, Make or node-gyp | `latest`, `<version>` |
| `slim` | Dependencies are JavaScript, TypeScript or ship compatible prebuilt binaries | `latest-slim`, `<version>-slim` |

The separate `secure` target ships as `latest-secure` and `<version>-secure`. Use [secure-run.sh](secure-run.sh) for its runtime restrictions. Do not open suspicious projects in VS Code or mount them into Docker.

For the smaller image, set `build.target` to `"slim"` in [devcontainer.json](.devcontainer/devcontainer.json) and run **Dev Containers: Rebuild Container**. If a package needs to compile native code, switch back to `"full"`.

## Build locally

Run these commands from the repository root with Docker BuildKit enabled.

```sh
docker build --target full -t bun-dev .devcontainer
docker build --target slim -t bun-dev:slim .devcontainer
docker run --rm -it -v "$PWD:/workspace" -w /workspace bun-dev:slim bash
```

Bun defaults to `latest`. Use `--build-arg VARIANT=1.4.5` or change `build.args.VARIANT` in VS Code to pin a release. Use `--pull` to refresh floating base images.

Node is on PATH even in noninteractive commands. In an interactive root Bash shell, use `nvm install 24` to install another version and `nvm use system` to return to the bundled LTS. In scripts, source `"$NVM_DIR/nvm.sh"` before calling nvm.

## Build performance

The image uses Node's Debian slim base. Docker installs development packages before copying Bun from the official Bun image. With the base and build settings unchanged, switching Bun versions replaces only the last layer. The release workflow saves BuildKit caches between runs.

To check local sizes, run `docker image ls bun-dev`. Compare results on the same Docker engine because image stores can report sizes differently.



## License

[MIT](LICENSE)
