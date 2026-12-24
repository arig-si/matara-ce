# The stand-in Extension of the acceptance stack: websocat listens for Matara and jq answers it.
FROM scratch AS websocat-amd64
ADD --checksum=sha256:cd26f92cb507f620e2d54fe6e126f4dc191f3eee90f2b53bccf07eac0645ec84 --chmod=755 \
  https://github.com/vi/websocat/releases/download/v1.14.2/websocat.x86_64-unknown-linux-musl /websocat

FROM scratch AS websocat-arm64
ADD --checksum=sha256:cdd6b0bee24c81c537cb9ef257b433625355e0bbe002235f8df1e70acbd2c1dd --chmod=755 \
  https://github.com/vi/websocat/releases/download/v1.14.2/websocat.aarch64-unknown-linux-musl /websocat

FROM websocat-${TARGETARCH} AS websocat

FROM debian:trixie-20261123-slim
RUN apt-get update && apt-get install -y --no-install-recommends jq \
 && rm -rf /var/lib/apt/lists/*
COPY --from=websocat /websocat /usr/local/bin/websocat
COPY extension.jq /extension.jq
USER nobody
CMD ["websocat", "--text", "--exit-on-eof", "--buffer-size", "1000000", "ws-l:0.0.0.0:8080", "sh-c:exec jq --unbuffered -cR -f /extension.jq"]
