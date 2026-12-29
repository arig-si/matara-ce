ARG ELIXIR_VERSION=1.20.5
ARG OTP_VERSION=29.1.2
ARG DEBIAN_VERSION=trixie-20261123-slim
ARG NODE_VERSION=22
ARG POSTGRES_VERSION=18
ARG CLAUDE_AGENT_ACP_VERSION=0.109.1

FROM node:${NODE_VERSION}-trixie-slim AS node

FROM hexpm/elixir:${ELIXIR_VERSION}-erlang-${OTP_VERSION}-debian-${DEBIAN_VERSION} AS base

ARG POSTGRES_VERSION
ARG CLAUDE_AGENT_ACP_VERSION

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      build-essential ca-certificates chromium-headless-shell curl gh git inotify-tools openssh-client postgresql-common \
 && echo 'create_main_cluster = false' >> /etc/postgresql-common/createcluster.conf \
 && /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh -y \
 && apt-get install -y --no-install-recommends "postgresql-${POSTGRES_VERSION}" \
 && rm -rf /var/lib/apt/lists/*

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules

RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx \
 && npm install --global --omit=dev "@agentclientprotocol/claude-agent-acp@${CLAUDE_AGENT_ACP_VERSION}" \
 && npm cache clean --force \
 && mkdir -p /opt/matara/bin \
 && ln -s /usr/local/bin/claude-agent-acp /opt/matara/bin/claude-agent-acp

RUN useradd --create-home --uid 1000 --shell /bin/bash node \
 && mkdir -p /workspace \
 && chown node:node /workspace

COPY --chmod=755 screenshot start-postgres /usr/local/bin/

USER node
ENV HOME=/home/node
ENV PATH="/home/node/.local/bin:${PATH}:/usr/lib/postgresql/${POSTGRES_VERSION}/bin"
ENV LANG=C.UTF-8 PGHOST=/tmp PGUSER=node

RUN initdb --pgdata=/home/node/postgres --auth=trust --encoding=UTF8 --locale=C.UTF-8 \
 && echo "unix_socket_directories = '/tmp'" >> /home/node/postgres/postgresql.conf

RUN mix local.hex --force && mix local.rebar --force

WORKDIR /workspace

FROM base AS seed
USER root
RUN mkdir /opt/matara-deps && chown node:node /opt/matara-deps
COPY --chmod=755 seed-matara-deps /usr/local/bin/
USER node
WORKDIR /opt/matara-deps
COPY --chown=node:node --from=matara mix.exs mix.lock ./
RUN mix deps.get --check-locked
COPY --chown=node:node --from=matara config config
RUN MIX_ENV=dev mix deps.compile && MIX_ENV=test mix deps.compile
RUN mix volt.priv.vendor deps/volt/priv/ts
COPY --chown=node:node --from=matara assets/package.json assets/npm.lock assets/
RUN mix run --no-start -e '{:ok, _} = Application.ensure_all_started(:req); File.cd!("assets", fn -> :ok = NPM.install(frozen: true) end)' \
 && rm -rf _build/dev/lib/matara
WORKDIR /workspace
COPY --chown=node:node --from=matara . matara
COPY --chown=node:node --from=design-system src ducktory-design-system/src
RUN cd matara && seed-matara-deps && mix assets.build

FROM base
COPY --from=seed --chown=node:node /opt/matara-deps /opt/matara-deps
COPY --from=seed --chown=node:node /home/node/.hex /home/node/.hex
COPY --from=seed --chown=node:node /home/node/.cache /home/node/.cache
COPY --from=seed --chown=node:node /home/node/.npm_ex /home/node/.npm_ex
COPY --from=seed /usr/local/bin/seed-matara-deps /usr/local/bin/seed-matara-deps
