const bedrock = require('bedrock-protocol')
const path = require('path')

// Safe diagnostic: expose only the Xbox Title endpoint's HTTP status and
// non-secret error fields. Never print request headers, tokens, or payloads.
const originalFetch = globalThis.fetch
globalThis.fetch = async (input, init) => {
  const url = typeof input === 'string' ? input : input && input.url
  const response = await originalFetch(input, init)
  if (url === 'https://title.auth.xboxlive.com/title/authenticate') {
    console.error('[AUTH-DIAG] Xbox title endpoint HTTP status:', response.status)
    if (!response.ok) {
      try {
        const body = await response.clone().json()
        console.error('[AUTH-DIAG] Xbox title error details:', JSON.stringify({
          Identity: body.Identity ?? null,
          XErr: body.XErr ?? null,
          Message: body.Message ?? null,
          Redirect: body.Redirect ?? null
        }))
      } catch {
        console.error('[AUTH-DIAG] Xbox title endpoint returned a non-JSON error body.')
      }
    }
  }
  return response
}

const host = process.env.MC_HOST
const port = Number(process.env.MC_PORT || 19132)

if (!host) {
  console.error('[ERROR] Set MC_HOST to the server LAN IP before running this probe.')
  process.exit(1)
}
if (!Number.isInteger(port) || port < 1 || port > 65535) {
  console.error('[ERROR] MC_PORT must be a valid UDP port.')
  process.exit(1)
}

const cacheRoot = process.env.LOCALAPPDATA || process.env.USERPROFILE || process.cwd()
const profilesFolder = path.join(cacheRoot, 'DragonMomBedrockProbe', 'AuthCache')

console.log('')
console.log('Dragon Mom - read-only Bedrock join probe')
console.log('Target:', host + ':' + port)
console.log('This test only authenticates, joins, observes chat, and reports spawn.')
console.log('It does not move, break/place blocks, send chat, or run commands.')
console.log('')

const client = bedrock.createClient({
  host,
  port,
  username: 'dragon-mom-readonly-probe',
  profilesFolder,
  authTitle: bedrock.title.MinecraftAndroid,
  deviceType: 'Android',
  deviceOS: 1,
  flow: 'live',
  onMsaCode: (data) => {
    console.log('')
    console.log('Microsoft sign-in is required.')
    console.log('Open:', data.verification_uri || 'https://www.microsoft.com/link')
    console.log('Enter this one-time code:', data.user_code)
    console.log('Do not send this code or any password to anyone, including this chat.')
    console.log('After approval, leave this window open.')
    console.log('')
  }
})

client.on('connect_allowed', () => console.log('[INFO] Client initialized; beginning the server connection attempt.'))
client.on('session', (profile) => {
  console.log('[OK] Microsoft/Xbox authentication produced a Bedrock session.')
  if (profile && profile.name) console.log('[INFO] Authenticated game profile:', profile.name)
})
client.on('join', () => console.log('[OK] Authenticated and joined the server.'))
client.on('spawn', () => console.log('[OK] Spawned into the world. Read-only observation is active.'))
client.on('text', (packet) => {
  if (packet && packet.message) {
    const sender = packet.source_name || 'Server'
    console.log('[CHAT]', sender + ':', packet.message)
  }
})
client.on('kick', (reason) => {
  console.error('[KICK] Server rejected the connection:', reason)
})
client.on('error', (error) => {
  console.error('[ERROR]', error && error.message ? error.message : String(error))
  if (error && error.stack) console.error('[ERROR] Stack trace:\n' + error.stack)
  if (error && (error.statusCode || error.status || error.code)) {
    console.error('[ERROR] Diagnostic codes:', JSON.stringify({
      statusCode: error.statusCode || null,
      status: error.status || null,
      code: error.code || null
    }))
  }
})
client.on('close', () => {
  console.log('[INFO] Connection closed.')
  process.exitCode = 0
})

process.on('SIGINT', () => {
  console.log('')
  console.log('Disconnecting read-only probe...')
  client.close()
})
