# The proxy that gives every stack on this machine its name (stack/proxy/compose.yaml). Sourced after lib.sh.

# An environment's name cannot start with a dot, so none has this folder.
PROXY_CA_DIR=$HOME/.matara/.localhost-proxy/ca
export PROXY_CA_DIR

# The certificate authority of the proxy's HTTPS. It can sign for *.localhost only, and the key of its
# root, which the computer trusts, is not kept.
create_proxy_ca() {
  [ ! -e "$PROXY_CA_DIR" ] || return 0
  local dir
  private_dir "$HOME/.matara"
  private_dir "$(dirname "$PROXY_CA_DIR")"
  dir=$(mktemp -d "$(dirname "$PROXY_CA_DIR")/new.XXXXXX")
  cat >"$dir/openssl.cnf" <<CNF
[req]
distinguished_name = name
[name]
[root]
basicConstraints = critical, CA:TRUE
keyUsage = critical, keyCertSign
subjectKeyIdentifier = hash
nameConstraints = critical, @localhost_only
[issuer]
basicConstraints = critical, CA:TRUE, pathlen:0
keyUsage = critical, keyCertSign
extendedKeyUsage = serverAuth
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid
nameConstraints = critical, @localhost_only
[localhost_only]
permitted;DNS = localhost
excluded;IP.0 = 0.0.0.0/0.0.0.0
excluded;IP.1 = 0:0:0:0:0:0:0:0/0:0:0:0:0:0:0:0
CNF
  (
    cd "$dir"
    umask 077
    openssl ecparam -name prime256v1 -genkey -noout -out root.key
    openssl ecparam -name prime256v1 -genkey -noout -out issuer.key
    openssl req -x509 -new -key root.key -sha256 -days 3650 -config openssl.cnf -extensions root \
      -subj "/CN=localhost-proxy ($(hostname -s), .localhost only)" -out root.crt
    openssl req -new -key issuer.key -config openssl.cnf -subj "/CN=localhost-proxy issuer" -out issuer.csr
    openssl x509 -req -in issuer.csr -CA root.crt -CAkey root.key -set_serial "0x$(openssl rand -hex 8)" \
      -sha256 -days 3650 -extfile openssl.cnf -extensions issuer -out issuer.crt
    rm root.key issuer.csr openssl.cnf
  ) 2>"$dir/openssl.log" || die "could not create the proxy's certificate authority: $(cat "$dir/openssl.log")"
  rm "$dir/openssl.log"
  mv "$dir" "$PROXY_CA_DIR"
}

start_proxy() {
  create_proxy_ca
  # By name: COMPOSE_PROJECT_NAME is the stack's here.
  docker compose --project-name localhost-proxy -f "$ROOT/stack/proxy/compose.yaml" up --detach --wait
}

# The proxy hears of a container a moment after it starts.
wait_for_name() {
  local deadline=$((SECONDS + 60))
  until curl --silent --fail --noproxy '*' --output /dev/null "$MATARA_URL/favicon.ico"; do
    [ "$SECONDS" -lt "$deadline" ] || die "Matara does not answer at $MATARA_URL, see: docker logs localhost-proxy-caddy-1"
    sleep 1
  done
}
