# The Workbench of the acceptance stack: websocat carries the agent's messages to the suite's stand-in.
FROM scratch AS websocat-amd64
ADD --checksum=sha256:cd26f92cb507f620e2d54fe6e126f4dc191f3eee90f2b53bccf07eac0645ec84 --chmod=755 \
  https://github.com/vi/websocat/releases/download/v1.14.2/websocat.x86_64-unknown-linux-musl /websocat

FROM scratch AS websocat-arm64
ADD --checksum=sha256:cdd6b0bee24c81c537cb9ef257b433625355e0bbe002235f8df1e70acbd2c1dd --chmod=755 \
  https://github.com/vi/websocat/releases/download/v1.14.2/websocat.aarch64-unknown-linux-musl /websocat

FROM websocat-${TARGETARCH} AS websocat

FROM debian:trixie-20261123-slim
COPY --from=websocat /websocat /usr/local/bin/websocat
RUN apt-get update \
  && apt-get install --yes --no-install-recommends curl git \
  && rm -rf /var/lib/apt/lists/* \
  && mkdir /workspace && chown nobody /workspace
ENV HOME=/workspace
USER nobody
WORKDIR /workspace
