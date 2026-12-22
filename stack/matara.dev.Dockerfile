# Matara with MIX_ENV=dev. The context is components/matara; its own Dockerfile builds the prod release.
ARG ELIXIR_VERSION=1.20.5
ARG OTP_VERSION=29.1.2
ARG DEBIAN_VERSION=trixie-20261123-slim

FROM hexpm/elixir:${ELIXIR_VERSION}-erlang-${OTP_VERSION}-debian-${DEBIAN_VERSION}

RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential ca-certificates curl git inotify-tools \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
ENV MIX_ENV=dev LANG=C.UTF-8

RUN mix local.hex --force && mix local.rebar --force

COPY mix.exs mix.lock ./
RUN mix deps.get --check-locked

COPY config config
RUN mix deps.compile

COPY priv priv
COPY lib lib
COPY assets assets
COPY rel rel
COPY --from=design-system /src /ducktory-design-system/src
RUN mix compile && mix matara.assets.install_npm

EXPOSE 4000
CMD ["sh", "-c", "mix ecto.create && mix ecto.migrate && exec mix phx.server"]
