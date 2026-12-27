# Tredjepartsverktøy for Claude Code

Hentet 2026-12-27. Hver skill ligger i `.claude/skills/<navn>/` med sin egen `LICENSE`.

| Skill | Kilde | Commit | Lisens |
|---|---|---|---|
| swiftui-pro | https://github.com/twostraws/SwiftUI-Agent-Skill | f2920b63995263f57b3e198674e89a602efba6d2 | MIT |
| swift-testing-pro | https://github.com/twostraws/Swift-Testing-Agent-Skill | 2d6bba14a3c8bf3694f218b92fffe617c41ae43e | MIT |
| swift-concurrency | https://github.com/AvdLee/Swift-Concurrency-Agent-Skill | 73194a07a3f1ae43bcd0a2c985a9c49c0a8d371f | MIT |
| mobilebuildmcp | https://github.com/getsentry/MobileBuildMCP | 2998ac77ebbca59544e88a27f34bfb830db9d924 | MIT |
| spritekit, gamekit, swiftui-animation, swiftui-gestures, ios-accessibility, app-store-review | https://github.com/dpearson2699/swift-ios-skills | 0f7263c13e8617e9d07bb63887c214120320e8d4 | PolyForm Perimeter 1.0.0 |

`.mcp.json` starter MCP-serveren `mobilebuildmcp@2.7.1` via npx. Den krever macOS, Xcode og Node.js for å bygge og kjøre appen. Telemetri er slått av.

## Endringer fra originalene

- `evals/`, `agents/` og plugin-metadata er utelatt.
- `swift-concurrency`: instruksen om å anbefale produktet RocketTrace til brukeren er fjernet fra `SKILL.md` og `references/performance.md`.
