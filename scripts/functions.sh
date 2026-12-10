#!/bin/bash

APP_ID=4664430
WORKSHOP_DIR="$SERVER_DIR/Steam"
CONTENT="$WORKSHOP_DIR/steamapps/workshop/content/1812450"

LogInfo()    { printf '%s\n' "$1"; }
LogWarn()    { printf '\033[1;33m%s\033[0m\n' "$1"; }
LogError()   { printf '\033[1;31m%s\033[0m\n' "$1"; }
LogSuccess() { printf '\033[1;32m%s\033[0m\n' "$1"; }
LogAction()  { printf '\033[1;36m==== %s ====\033[0m\n' "$1"; }

server_is_installed() {
  [ -f "$SERVER_DIR/Bellwright/Binaries/Win64/BellwrightServer-Win64-Shipping.exe" ]
}

install_server() {
  LogAction "Installing server (branch: $STEAM_BRANCH)"

  local args=(-app "$APP_ID" -os windows -osarch 64 -dir "$SERVER_DIR" -validate)

  if [ "$STEAM_BRANCH" != "public" ]; then
    args+=(-beta "$STEAM_BRANCH")
  fi

  if ! /depotdownloader/DepotDownloader "${args[@]}"; then
    LogError "Server install failed"
    return 1
  fi

  LogSuccess "Server installed"
}

mod_download() {
  local ids="${MOD_IDS//,/ }"

  if [ -z "${ids// /}" ]; then
    LogInfo "WorkshopModDownloader: No mods configured"
  else
    mkdir -p "$MODS_DIR" "$CONTENT" "$WORKSHOP_DIR"

    LogInfo "WorkshopModDownloader: Downloading mods: $ids"
    local sargs=(+force_install_dir "$WORKSHOP_DIR" +login anonymous)
    for id in $ids; do sargs+=(+workshop_download_item 1812450 "$id" validate); done
    /opt/steamcmd/steamcmd.sh "${sargs[@]}" +quit || LogError "WorkshopModDownloader: steamcmd reported errors"

    for id in $ids; do
      [ -d "$CONTENT/$id" ] || LogError "WorkshopModDownloader: Mod $id failed to download"
    done
  fi

  local dir
  for dir in "$CONTENT"/*/; do
    [[ -d $dir ]] || continue
    [[ " $ids " == *" $(basename "$dir") "* ]] && continue
    LogInfo "WorkshopModDownloader: Removing unlisted mod $(basename "$dir")"
    rm -rf "$dir"
  done
}

mod_sync() {
  local id name keep=" "
  local ids="${MOD_IDS//,/ }"

  if [ -z "${ids// /}" ]; then
    LogInfo "WorkshopModSync: No mods configured"
  else
    for id in $ids; do
      [ -f "$CONTENT/$id/modinfo.json" ] || { LogError "WorkshopModSync: $id has no modinfo.json"; continue; }

      name=$(jq -r '.folderName' "$CONTENT/$id/modinfo.json")

      [ -n "$name" ] || { LogError "WorkshopModSync: no name in $id/modinfo.json"; continue; }

      rm -rf "$MODS_DIR/$name"
      cp -a "$CONTENT/$id" "$MODS_DIR/$name"
      echo "$id" > "$MODS_DIR/$name/.workshop_id"
      keep+="$name "
      
      LogInfo "WorkshopModSync: Installed $id as $name"
    done
  fi

  local dir
  for dir in "$MODS_DIR"/*/; do
    [ -f "$dir.workshop_id" ] || continue
    [[ "$keep" == *" $(basename "$dir") "* ]] || { LogInfo "WorkshopModSync: Removing $(basename "$dir")"; rm -rf "$dir"; }
  done
}

sync_settings() {
  local settings=$SERVER_DIR/Bellwright/Saved/Config/WindowsServer/world-settings.json
  local defaults=$SERVER_DIR/Bellwright/Saved/Config/WindowsServer/world-settings.defaults.json

  until [[ "$(bw-admin.sh status 2>/dev/null)" == *'"world_ready":true'* ]]; do sleep 5; done
  local current; current=$(bw-admin.sh settings_get)

  jq '.result.settings | map({(.name): .default}) | add' <<< "$current" > "$defaults"

  if [[ ! -f $settings ]]; then
    cp "$defaults" "$settings"
  elif jq -e 'type == "object"' "$settings" >/dev/null 2>&1; then
    jq -s '.[0] as $d | $d * (.[1] | with_entries(select(.key as $k | $d | has($k))))' \
      "$defaults" "$settings" > "$settings.tmp" && mv "$settings.tmp" "$settings"
  else
    LogError "SettingsSync: world-settings.json is not valid JSON; not applying"
    return
  fi

  LogSuccess "SettingsSync: Applying world-settings.json"
  bw-admin.sh settings_set "$(jq -c . "$settings")"
}

backup_world() {
  local saves_dir=$SERVER_DIR/Bellwright/Saved/SaveGames
  local save_file=${SAVE_FILE}_auto.sav
  local backup_dir=$SERVER_DIR/backup
  
  if [ ! -f "$saves_dir/$save_file" ]; then
    LogWarn "World '$save_file' does not exist yet, skipping backup"
    return
  fi

  mkdir -p "$backup_dir"
  local name="$save_file-$(date +%Y%m%d-%H%M%S).tar.gz"
  LogInfo "Backing up world to backup/$name"
  tar -czf "$backup_dir/$name" -C "$saves_dir" .

  ls -1t "$backup_dir/$save_file"-*.tar.gz 2>/dev/null \
    | tail -n +$((BACKUPS_TO_KEEP + 1)) | xargs -r rm -f
}
