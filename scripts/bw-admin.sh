#!/usr/bin/env bash
# usage: bw-admin.sh <cmd> ['<json args>']
set -euo pipefail
SECRET="${MIST_ADMIN_SECRET:-$(cat /tmp/.mist_admin_secret)}"
ARGS="${2:-{\}}"
exec 4<>"/dev/tcp/127.0.0.1/${MIST_ADMIN_PORT:-27266}"
printf '{"secret":"%s"}\n' "$SECRET" >&4
read -r -t 5 -u 4 _                      # hello
printf '{"id":1,"cmd":"%s","args":%s}\n' "$1" "$ARGS" >&4
read -r -t 30 -u 4 reply && echo "$reply"
exec 4>&- 4<&-