#!/usr/bin/env bash
# Rebuilds every image of this checkout's stack from components/, then starts it.
source "$(dirname "$0")/lib.sh"
load_settings
compose --profile images build
exec "$(dirname "$0")/up.sh"
