#!/usr/bin/env node
'use strict'

// Phase 0 only: send a Bedrock status ping. This does not log in,
// join a world, change world data, or send gameplay actions.
const bedrock = require('bedrock-protocol')

const host = process.env.MC_HOST
const port = Number(process.env.MC_PORT || 19132)
const timeout = Number(process.env.MC_PING_TIMEOUT || 2500)

if (!host) {
  console.error('Missing MC_HOST. Set it to the Minecraft host LAN IP.')
  process.exit(2)
}

if (!Number.isInteger(port) || port < 1 || port > 65535) {
  console.error('MC_PORT must be an integer from 1 to 65535.')
  process.exit(2)
}

async function main () {
  console.log(`Probing Bedrock server at ${host}:${port} (timeout ${timeout}ms)...`)
  try {
    const result = await bedrock.ping({ host, port, timeout })
    console.log(JSON.stringify({
      reachable: true,
      host,
      port,
      edition: 'Minecraft Bedrock',
      transport: result.transport || 'unknown',
      motd: result.motd || null,
      version: result.version || null,
      protocol: result.protocol || null,
      players: result.players || null
    }, null, 2))
    console.log('Probe succeeded. This confirms status discovery only; it does not prove a bot can join.')
  } catch (error) {
    console.error(JSON.stringify({
      reachable: false,
      host,
      port,
      error: error.message,
      hint: 'Check that multiplayer/LAN is enabled, both devices share a reachable network, and the host/port are correct.'
    }, null, 2))
    process.exitCode = 1
  }
}

main()
