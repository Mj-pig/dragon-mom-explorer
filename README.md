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

### Compatibility basis

The upstream `bedrock-protocol` project lists Bedrock 1.26.70 support. Protocol support alone does not guarantee every host topology is compatible.

- https://github.com/PrismarineJS/bedrock-protocol
- https://github.com/PrismarineJS/bedrock-protocol/blob/master/docs/API.md
