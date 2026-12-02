const fs = require('fs')
const path = require('path')

const root = path.resolve(__dirname, '..')
const required = [
  'SKILL.md',
  'README.md',
  'TESTING.md',
  'NOTICE.md',
  'UPSTREAM-LICENSE',
  'references/commands.md',
  'references/maintenance.md',
  'references/redteam.md',
]
const missing = required.filter((file) => !fs.existsSync(path.join(root, file)))
const main = fs.readFileSync(path.join(root, 'SKILL.md'), 'utf8')
const redteam = fs.readFileSync(path.join(root, 'references', 'redteam.md'), 'utf8')
const tools = new Set([...redteam.matchAll(/`(redteam_[a-z0-9_]+)`/g)].map((match) => match[1]))
const bundledSkills = [
  'active-scan', 'asset-correlation', 'browser-automation', 'chisel-tunnel',
  'cn-proxy-pool', 'credential-attack', 'dir-bruteforce', 'fofa-recon',
  'frp-tunnel', 'fscan-intranet', 'gogo-intranet', 'kimi-webbridge',
  'lateral-movement', 'nuclei-scan', 'passive-recon', 'recon-pipeline',
  'redteam-setup', 'shell-handler', 'suo5-tunnel', 'unauth-exploit',
  'vps-reverse-shell', 'web-fingerprint', 'webshell-toolkit',
]
const result = {
  missing,
  hasFrontmatter: main.startsWith('---\n') && main.includes('name: dsh-purge-community'),
  redteamTools: tools.size,
  missingBundledSkills: bundledSkills.filter((name) => !redteam.includes('`' + name + '`')),
}
console.log(JSON.stringify(result, null, 2))
if (missing.length || !result.hasFrontmatter || tools.size !== 64 || result.missingBundledSkills.length) {
  process.exitCode = 1
}
