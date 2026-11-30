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
