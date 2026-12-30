# dragon-mom-explorer

Experiments toward a practical Minecraft Bedrock companion.

## Milestone 0: LAN status probe

This prototype tests whether a computer can discover a Bedrock server hosted by another device on the same reachable network.

It performs **only a status ping**. It does not authenticate, join a world, read or modify world files, send chat, or control a player.

### Requirements

- Node.js 24 or newer
- Android phone and computer on the same reachable local network
- Multiplayer/LAN visibility enabled for the test world

### Install

```sh
npm install
```

### Easiest option on Windows

1. Download the repository branch as a ZIP and extract it.
2. Double-click `run-probe-windows.cmd`.
3. Enter the phone's LAN IP address when prompted. Press Enter to use UDP port `19132`.
4. The first run installs dependencies automatically; keep the window open until the result appears.

The launcher checks for Node.js 24 or newer and only runs the status probe. It does not request Microsoft/Xbox credentials.

To find the phone IP, open the connected Wi-Fi network's details in Android Settings and look for **IP address**. Menu names vary by phone.

### Run

Find the Android device's LAN IP address in its network settings.

Windows PowerShell:

```powershell
$env:MC_HOST="192.168.1.123"
$env:MC_PORT="19132"
npm run probe
```

macOS / Linux:

```sh
MC_HOST=192.168.1.123 MC_PORT=19132 npm run probe
```

Replace the example IP with the phone's actual LAN IP. The default port is UDP 19132.

### Results

- `reachable: true`: a Bedrock status response was received. This does **not** prove that a bot can authenticate or join the Android-hosted world.
- `reachable: false`: discovery failed. Possible causes include LAN isolation, phone IP changes, multiplayer visibility, firewall/router behavior, or the Android client not exposing a compatible endpoint.

### Next milestone

If the phone-hosted world is not reachable, investigate a headless Bedrock Dedicated Server on the Windows PC (no dedicated GPU required), with the phone joining as the player.

A later milestone can test authenticated bot login and spawn. Never put Microsoft/Xbox passwords, access tokens, or recovery codes in this repository.

### Fallback: a PC-hosted Bedrock Dedicated Server

If the Android-hosted world does not answer the LAN probe, the next option is the free official Bedrock Dedicated Server (BDS). The Windows server runs separately from the Minecraft client; the Android phone can remain the device you play on.

Official setup guide: https://learn.microsoft.com/en-us/minecraft/creator/documents/bedrockserver/getting-started?view=minecraft-bedrock-stable
Official download: https://www.minecraft.net/en-us/download/server/bedrock

Important checks before choosing this route:

- The official guide supports Windows 10 (version 1703) or later and explains how another device joins using the PC's LAN IP and the default port 19132.
- The guide says client and server protocol versions must match. Your Android client version should be checked against the exact BDS download before we install anything.
- Existing Bedrock worlds can be copied into the BDS `worlds/` folder, then selected with `level-name` in `server.properties`.
- **Android world backup depends on its storage setting.** Minecraft's official Android instructions say direct USB copying is available when the world's File Storage Location was set to **External**. The documented path is `Android/data/com.mojang.minecraftpe/files/games/com.mojang/minecraftWorlds`. If the world uses **Application** storage, Minecraft directs users to its Realms transfer instructions instead.
- We will make a separate backup and never overwrite the original phone world. Do not change storage settings or move the only copy of a world as part of a test.

Android backup instructions: https://help.minecraft.net/hc/en-us/articles/26883028637965-Save-a-Backup-of-Minecraft-Bedrock-Edition-Worlds-on-Android

This is a fallback plan, not a claim that BDS or a bot has already been installed or tested on your PC.

### Read-only authenticated join test

Once a reachable server is available (the Android-hosted world or the optional PC BDS), run `join-probe-windows.cmd` from the extracted project folder.

- Enter the server's LAN IP and UDP port (usually 19132).
- The first sign-in uses Microsoft's one-time device-code flow. The console shows the official sign-in URL and a temporary code. Enter it only on the Microsoft page; never paste it into chat, an issue, or this repository.
- The probe identifies itself as the Android Bedrock client for authentication (`MinecraftAndroid`, Android device OS). The upstream 3.62.0 auth implementation maps that title to DeviceOS 1; this was checked against the exact dependency source rather than inferred from the generic API page.
- Authentication cache is stored outside the project under the Windows user profile, not committed to Git.
- This probe only authenticates, joins, listens for chat, and reports whether the bot spawned. It sends no movement, block, chat, or command actions.
- Press Ctrl+C to disconnect.

Use an account that is allowed to join the server. This is an experimental client, not a guarantee that every Microsoft account or server configuration will work.

### Optional Windows preparation helper for the matching BDS version

The version history lists Windows Bedrock Dedicated Server **1.26.70.3**, matching the Android client version recorded for this project. The versioned archive is hosted on the official Minecraft download domain:

https://www.minecraft.net/bedrockdedicatedserver/bin-win/bedrock-server-1.26.70.3.zip

If the phone-hosted LAN probe fails and we decide to use BDS, run `prepare-bds-windows.cmd`. It downloads and extracts the archive into a new versioned folder. It does **not** start the server, accept the EULA, import a world, or change anything on the phone.

Before starting the server, read the included EULA and only set `eula=true` if you agree. We will separately verify a backup of the phone world before importing any copy. Keep the original phone world untouched.

### Compatibility basis

The upstream `bedrock-protocol` project lists Bedrock 1.26.70 support. Protocol support alone does not guarantee every host topology is compatible.

- https://github.com/PrismarineJS/bedrock-protocol
- https://github.com/PrismarineJS/bedrock-protocol/blob/master/docs/API.md
