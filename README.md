<!-- markdownlint-disable-next-line -->
![marketing_assets_banner](https://github.com/user-attachments/assets/b8b4ae5c-06bb-46a7-8d94-903a04595036)
[![GitHub License](https://img.shields.io/github/license/indifferentbroccoli/abiotic-factor-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/bellwright-server-docker/blob/main/LICENSE)
[![GitHub Release](https://img.shields.io/github/v/release/indifferentbroccoli/abiotic-factor-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/bellwright-server-docker/releases)
[![GitHub Repo stars](https://img.shields.io/github/stars/indifferentbroccoli/abiotic-factor-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/bellwright-server-docker)
[![Discord](https://img.shields.io/discord/798321161082896395?style=for-the-badge&label=Discord&labelColor=5865F2&color=6aa84f)](https://discord.gg/indifferentbroccoli)
[![Docker Pulls](https://img.shields.io/docker/pulls/indifferentbroccoli/bellwright-server-docker?style=for-the-badge&color=6aa84f)](https://hub.docker.com/r/indifferentbroccoli/bellwright-server-docker)

Game server hosting

Fast RAM, high-speed internet

Eat lag for breakfast

[Try our Bellwright server hosting free for 2 days!](https://indifferentbroccoli.com/bellwright-server-hosting)

## Bellwright Dedicated Server Docker

A Docker container for running anBellwright dedicated server. Server files are downloaded with
[DepotDownloader](https://github.com/SteamRE/DepotDownloader). The server binary is
Windows-only and runs via Wine.

## Server Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| CPU      | 2 cores | 4+ cores    |
| RAM      | 8GB     | 16GB         |
| Storage  | 15GB    | 20GB        |

## How to use

Copy the .env.example file to a new file called .env. Then use either `docker compose` or `docker run`

> [!IMPORTANT]
> The server runs as user and group 1000, not root. The folder you mount must be owned by that user, for example `sudo chown -R 1000:1000 ./server-files`.
> To use a different id, set `user: "1001:1001"` in docker compose or `--user 1001:1001` with docker run, and give your folder to that id instead.

### Docker compose

```yaml
services:
  bellwright:
    image: indifferentbroccoli/bellwright-server-docker
    restart: unless-stopped
    container_name: bellwright
    stop_grace_period: 30s
    ports:
      - 7777:7777/udp
      - 27015:27015/udp
      - 27265:27265/udp
    env_file:
      - .env
    volumes:
      - ./server-files:/data/server-files
```

Then run:

```bash
docker compose up -d
```

### Docker Run

```bash
docker run -d \
    --restart unless-stopped \
    --name bellwright \
    --stop-timeout 30 \
    -p 7777:7777/udp \
    -p 27015:27015/udp \
    -p 27265:27265/udp \
    --env-file .env \
    -v ./server-files:/data/server-files \
    indifferentbroccoli/bellwright-server-docker
```

## Environment Variables

| Variable          | Default                                    | Info                                                                          |
|-------------------|--------------------------------------------|-------------------------------------------------------------------------------|
| SERVER_NAME       | Indifferent Broccoli Abiotic Factor Server | Name shown in the server browser                                              |
| SERVER_PASSWORD   | changeme                                   | Password required to join. Leave empty for no password                        |
| MAX_PLAYERS       | 6                                          | Maximum number of players                                                     |
| GAME_PORT         | 7777                                       | Game port. Must match the published host port                                 |
| QUERY_PORT        | 27015                                      | Query port. Steam query port.                                                 |
| PING_PORT         | 27265                                      | Ping port. Use for the server browser.                                        |
| WORLD_NAME        | MyWorld                                    | Name of the world save file                                                   |
| UPDATE_ON_START   | true                                       | Download and validate server files on every startup. Set to `false` to skip   |
| STEAM_BRANCH      | public                                     | Steam branch to install                                                       |
| BACKUPS_TO_KEEP   | 2                                          | Number of world backups taken on startup to keep                              |
| MOD_IDS           |                                            | Optional: Steam Workshop mod IDs separated by commas, e.g. `6411576,6366173` |

## Port Forwarding

Forward the following ports to your server:

* `7777/udp` - Game port
* `27015/udp` - Query port
* `27265/udp` - Server Browser port

> [!NOTE]
> The server advertises its own ports to Steam, so to use different ports change `GAME_PORT`/`QUERY_PORT`
> and publish them on the same host port, e.g. `7780:7780/udp`. Mapping `7780:7777/udp` will not work.

## World Settings
World settings are applied on startup in our container via the file `/server-files/Bellwright$ vim Saved/Config/WindowsServer/world-settings.json`

#### Raids

| Setting | Description | Type | Default | Options |
|---|---|---|---|---|
| `raids_enabled` | Enable raids on your settlements | bool | `true` | `true`, `false` |
| `raids_on_outposts_enabled` | Allow raids to target outposts | bool | `true` | `true`, `false` |
| `raid_frequency` | How often raids happen | enum | `Medium` | `Low`, `Medium`, `High` |
| `raid_strength` | How strong raids are | enum | `Medium` | `Easy`, `Medium`, `Hard`, `VeryHard`, `Impossible` |
| `brigands_raid_frequency` | How often brigand reclamation parties attack | enum | `Medium` | `Low`, `Medium`, `High` |
| `brigands_raid_strength` | How strong brigand reclamation parties are | enum | `Medium` | `Easy`, `Medium`, `Hard`, `VeryHard`, `Impossible` |
| `multiple_threats_enabled` | Allow multiple threats at the same time | bool | `false` | `true`, `false` |

#### Bandits

| Setting | Description | Type | Default | Options |
|---|---|---|---|---|
| `bandits_migration_frequency` | How often bandits migrate and set up new camps | enum | `Medium` | `None`, `Low`, `Medium`, `High` |
| `bandit_patrols_frequency` | How often bandit patrols roam | enum | `Medium` | `Low`, `Medium`, `High` |
| `bandit_patrols_strength` | How strong bandit patrols are | enum | `Medium` | `Low`, `Medium`, `High` |

#### Survival

Multipliers: `1` is normal, lower is slower or easier, higher is faster or harder.

| Setting | Description | Type | Default | Range |
|---|---|---|---|---|
| `food_spoilage_speed` | How fast food spoils | number | `1` | `0.25` – `2` |
| `hunger_speed` | How fast characters get hungry | number | `1` | `0.25` – `2` |
| `equipment_breaking_speed` | How fast equipment wears out | number | `1` | `0.25` – `2` |
| `skills_learning_speed` | How fast skills level up | number | `1` | `0.5` – `2` |

#### Combat

| Setting | Description | Type | Default | Options / Range |
|---|---|---|---|---|
| `melee_damage` | Melee damage multiplier | number | `1` | `0.25` – `4` |
| `ranged_damage` | Ranged damage multiplier | number | `1` | `0.25` – `4` |
| `weapon_requirements_enabled` | Weapons require the matching skill level | bool | `true` | `true`, `false` |
| `armor_requirements_enabled` | Armor requires the matching skill level | bool | `true` | `true`, `false` |

#### Villages

| Setting | Description | Type | Default | Range |
|---|---|---|---|---|
| `village_needs` | How much villages need (consumption) | number | `1` | `0.25` – `2` |
| `village_needs_prosperity_reward` | Prosperity gained when village needs are met | number | `1` | `0.5` – `2` |
| `village_needs_prosperity_penalty` | Prosperity lost when village needs aren't met | number | `1` | `0.25` – `2` |

#### Other

| Setting | Description | Type | Default | Options |
|---|---|---|---|---|
| `fishing_difficulty_preset` | Fishing minigame difficulty | enum | `Medium` | `Easy`, `Medium`, `Hard`, `VeryHard` |
| `show_dialogue_choice_effects` | Show the effects of dialogue choices before picking | bool | `true` | `true`, `false` |

> [!WARNING]
> The file needs to be formatted as a proper json.
> Enum values are case-sensitive: `VeryHard`, not `Very hard`. Invalid values are rejected by the server and logged at startup.

## Mist Admin CLI

> [!NOTE]
> To run mist admin commands you'll use docker exec like so: `sudo docker exec bellwright /home/steam/server/bw-admin.sh [command]`

### Available Commands
| Command            | Arguments            | What it does                                                                                                                                      |
| ------------------ | -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| `status`           | none                 | Returns `uptime_s`, `save_file`, `max_players`, `players`, `heartbeat_age_ms`, `memory_mb`, `avg_tick_ms`, `build`, `game_version`, `world_ready` |
| `saveworld`        | none                 | Saves now. It can refuse with `in_combat`, `travel_pending`, `not_in_progress` or `no_world`.                                                     |
| `shutdown`         | none                 | Saves, then exits (you saw `"save":"queued"`)                                                                                                     |
| `broadcast`        | `message` (string)   | Sends an in-game announcement                                                                                                                     |
| `countdown`        | `seconds` (number)   | Shutdown countdown (`ShutdownCountdown`), useful for warning players before a restart                                                             |
| `countdown_cancel` | none                 | Cancels the countdown                                                                                                                             |
| `exec`             | `command` (string)   | Runs a server console command                                                                                                                     |
| `settings_get`     | none                 | Lists the world settings with their `kind`, `label`, `options` and current values                                                                 |
| `settings_set`     | one or more settings | Changes world rules while the server runs                                                                                                         |
| `set_server_name`  | `name` (string)      | Renames the server without a restart                                                                                                              |

## Mods

> [!NOTE]
> The server expects mods to be in `/server-files/Mods` and that directory is scanned by the server on startup.
> Nexus mods and Steam Workshop mods can both be added to the server.
> Mods downloaded from the workshop will automatically be moved here and formatted as the server expects, removing the mod id from the environment variable will delete it from the server. 

## Support

For issues and questions:
* GitHub Issues: [Report an issue](https://github.com/indifferentbroccoli/bellwright-server-docker/issues)
* Game Server Hosting: [indifferentbroccoli.com](https://indifferentbroccoli.com)
-->
