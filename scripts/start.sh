#!/bin/bash
source /home/steam/server/functions.sh

cd "$SERVER_DIR" || exit 1

args=(
    "Karvenia_08?listen?MaxSessionPlayers=${MAX_PLAYERS:-8}"
    "-PlatformMode=${PLATFORM:-Crossplay}"
    "-ServerName=${SERVER_NAME:-Indifferent Broccoli Bellwright Server}"
    "-SaveFile=${SAVE_FILE:-World}"
    "-Port=${GAME_PORT:-7777}"
    "-QueryPort=${QUERY_PORT:-27015}"
    "-PingPort=${PING_PORT:-27265}"
    "-ServerFpsCap=${FPS_CAP:-60}"
    "-ModsDir=$(winepath -w "$MODS_DIR")"
    -nullrhi -unattended -log
)

if [ "${PAUSE_EMPTY:-true}" = false ]; then
    args+=(-NoPauseWhenEmpty)
fi

LogAction "Starting server"
LogInfo "Arguments: ${args[*]}"

if [ -n "$SERVER_PASSWORD" ]; then
    args+=("-ServerPassword=${SERVER_PASSWORD}")
fi

wine $SERVER_DIR/Bellwright/Binaries/Win64/BellwrightServer-Win64-Shipping.exe "${args[@]}"