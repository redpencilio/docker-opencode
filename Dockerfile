FROM mikefarah/yq:4 AS yq
FROM node:26-slim

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
      git curl ca-certificates openssh-client \
      python3 python3-pip python-is-python3 \
      ripgrep fd-find jq tree less file unzip procps make \
      sqlite3 libxml2-utils shellcheck poppler-utils \
      raptor2-utils \
    && ln -s /usr/bin/fdfind /usr/local/bin/fd \
    && rm -rf /var/lib/apt/lists/*

# Firefox ESR + shared libraries needed to run it headless.
RUN apt-get update && apt-get install -y --no-install-recommends \
      firefox-esr \
      libgtk-3-0 \
      libdbus-glib-1-2 \
      libxt6 \
      libx11-xcb1 \
      libasound2t64 \
      libnss3 \
      fonts-liberation \
    && rm -rf /var/lib/apt/lists/*

# Docker CLI + compose plugin — CLIENT ONLY.
RUN install -m 0755 -d /etc/apt/keyrings \
    && curl -fsSL https://download.docker.com/linux/debian/gpg \
         -o /etc/apt/keyrings/docker.asc \
    && chmod a+r /etc/apt/keyrings/docker.asc \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
         > /etc/apt/sources.list.d/docker.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
         docker-ce-cli \
         docker-compose-plugin \
    && rm -rf /var/lib/apt/lists/*

COPY --from=yq /usr/bin/yq /usr/local/bin/yq

RUN npm install -g \
      @opencode/cli@2 \
      typescript \
      typescript-language-server \
      pyright \
      eslint \
      @ast-grep/cli \
    # opencode ships a ~260MB binary per libc variant; this image is glibc,
    # so the musl builds are dead weight.
    && rm -rf /usr/local/lib/node_modules/@opencode/cli/node_modules/@opencode/cli-*-musl \
    && npm cache clean --force

ENV NODE_PATH=/usr/local/lib/node_modules

WORKDIR /workspace

CMD ["sleep", "infinity"]
