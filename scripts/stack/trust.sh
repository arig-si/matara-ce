#!/usr/bin/env bash
# Makes this Mac trust the proxy's certificate authority, for your user only. macOS asks for your password.
source "$(dirname "$0")/lib.sh"
source "$(dirname "$0")/proxy.sh"

create_proxy_ca
[ "$(uname -s)" = Darwin ] || die "only macOS is supported; trust $PROXY_CA_DIR/root.crt yourself"
security add-trusted-cert -r trustRoot -p ssl -k "$HOME/Library/Keychains/login.keychain-db" "$PROXY_CA_DIR/root.crt"
echo "trusted: the stacks open over https:// too"
