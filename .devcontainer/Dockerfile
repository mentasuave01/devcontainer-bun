ARG VARIANT=latest
FROM oven/bun:${VARIANT} AS bun

# Keep Node and the native toolchain cached across Bun updates.
FROM node:lts-bookworm-slim AS base
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl git openssh-client python3 xz-utils \
    && rm -rf /var/lib/apt/lists/* \
    && ln -s bun /usr/local/bin/bunx \
    && groupmod -n bun node \
    && usermod -l bun -d /home/bun -m -s /bin/bash node

# Use the bundled Node by default. nvm can install and switch versions in Bash.
ARG NVM_VERSION=v0.42.0
ENV NVM_DIR=/root/.nvm BUN_INSTALL_BIN=/usr/local/bin
RUN mkdir -p "$NVM_DIR" \
    && curl -fsSL --retry 3 "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/nvm.sh" -o "$NVM_DIR/nvm.sh" \
    && echo '. "$NVM_DIR/nvm.sh"' >> /root/.bashrc

WORKDIR /com.docker.devenvironments.code/
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["/usr/local/bin/bun"]

FROM base AS native
RUN apt-get update && apt-get install -y --no-install-recommends build-essential \
    && rm -rf /var/lib/apt/lists/*

FROM base AS slim
COPY --link --from=bun /usr/local/bin/bun /usr/local/bin/docker-entrypoint.sh /usr/local/bin/

# Runtime isolation is enforced by secure-run.sh, not by the image alone.
FROM slim AS secure
ENV HOME=/work TMPDIR=/work
WORKDIR /work
COPY secure.py /usr/local/lib/secure.py
USER 1000:1000
ENTRYPOINT ["/usr/bin/python3", "-I", "/usr/local/lib/secure.py"]
CMD ["help"]

FROM native AS full
COPY --link --from=bun /usr/local/bin/bun /usr/local/bin/docker-entrypoint.sh /usr/local/bin/
