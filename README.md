# Bun dev container

[![Publish images](https://github.com/mentasuave01/devcontainer-bun/actions/workflows/build.yaml/badge.svg)](https://github.com/mentasuave01/devcontainer-bun/actions/workflows/build.yaml)

Run the current full image in your project directory. Use `latest-slim` to skip the compiler toolchain.

```sh
docker run --pull=always --rm -it -v "$PWD:/workspace" -w /workspace ghcr.io/mentasuave01/devcontainer-bun:latest bash
```

## VS Code

Open the repository in VS Code with Docker and the [Dev Containers extension](https://code.visualstudio.com/docs/devcontainers/containers) installed. Run **Dev Containers: Reopen in Container**. To use this setup in another project, copy the `.devcontainer` directory into its root.

## Choose an image

Both targets include Bun, bunx, Node.js LTS, nvm, Python 3, Git, SSH and curl. They support Linux on AMD64 and ARM64.

| Docker target | Use it when | Release tag |
| --- | --- | --- |
| `full` (default) | Dependencies need a C or C++ compiler, Make or node-gyp | `latest`, `<version>` |
| `slim` | Dependencies are JavaScript, TypeScript or ship compatible prebuilt binaries | `latest-slim`, `<version>-slim` |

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

## Automatic updates

The [release workflow](.github/workflows/build.yaml) runs daily at 03:17 UTC and when the Dockerfile or release workflow changes on main. It selects the latest stable Bun release, pulls the current Node LTS base and publishes both architectures for both targets to [GHCR](https://github.com/mentasuave01/devcontainer-bun/pkgs/container/devcontainer-bun) and [Docker Hub](https://hub.docker.com/r/mentasuave01/devcontainer-bun). Sunday builds refresh Debian packages without using the layer cache.

[Compose](compose-dev.yaml) pulls the current full image on `docker compose -f compose-dev.yaml up -d`. Existing running containers keep their installed versions until recreated. For local Dockerfile builds, rebuild with `--pull` to refresh the base images.

Version tags such as `1.4.5` and `1.4.5-slim` pin Bun. Their other packages can change on rebuild. Pin the image digest for a fully reproducible environment.

To republish manually, open **Actions → Publish Bun dev containers → Run workflow**. Leave the version blank for the current stable release. To rebuild an older release, enter its version and disable **setLatest**.

## License

[MIT](LICENSE)
