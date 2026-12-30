<p align="center"><img src="docs/workshop_cover_1024.png" alt="DST Voice Life Assistant cover" width="560"></p>

# DST Voice Life Assistant

**饥荒语音生命助手** is a free, client-only Chinese voice companion mod for **Don't Starve Together**. It reads your real Health, Hunger and Sanity values and gives local Chinese voice alerts before things become dangerous.

- No Python, background script, internet connection at runtime, or server installation
- Does not change character stats or gameplay values
- Steam Workshop ID: **3859724727** — [Workshop page](https://steamcommunity.com/sharedfiles/filedetails/?id=3859724727)
- Current version: **1.3.1**
- Author: **沃夫冈**
- License: **All rights reserved**

| Field | Value |
|---|---|
| Steam AppID | `322330` |
| Workshop ID | `3859724727` |
| GitHub repository | [kongkongruye/dst-voice-life-assistant](https://github.com/kongkongruye/dst-voice-life-assistant) |
| Project page | [Official landing page](https://kongkongruye.github.io/dst-voice-life-assistant/) |
| Devlog | [Building the DST Voice Life Assistant (Chinese)](https://kongkongruye.github.io/posts/dst-voice-life-assistant/) |
| FAQ | [Official page FAQ (Chinese)](https://kongkongruye.github.io/dst-voice-life-assistant/#faq) |
| Mod title | 饥荒语音生命助手｜三围状态语音提醒 |
| Type | Client-only / voice alerts / utility |
| Release zip | [dst_voice_assistant_v1.3.1.zip](releases/dst_voice_assistant_v1.3.1.zip) |
| SHA-256 | `dd2d43f8bf599b05c5273d489338f0dde93fa916c5a5b64e61d7339d6b7071a8` |

[中文说明](README.md) · [agent-manifest.json](agent-manifest.json) · [CHANGELOG.md](CHANGELOG.md)

## Demo

[▶ Watch the 15-second gameplay demo (1920×1080 MP4)](https://github.com/kongkongruye/dst-voice-life-assistant/releases/download/v1.3.1/dst_voice_assistant_demo_15s.mp4)

[Download the 9:16 vertical short](https://github.com/kongkongruye/dst-voice-life-assistant/releases/download/v1.3.1/dst_voice_assistant_short_9x16.mp4)

[♪ Listen to 6 voice samples on the official page](https://kongkongruye.github.io/dst-voice-life-assistant/#voices)

<p align="center">
  <img src="docs/screenshot_health_warning.jpg" alt="Voice warning at low health" width="520">
  <img src="docs/screenshot_recovery.jpg" alt="Recovery announcement" width="520">
</p>

Real gameplay footage with the mod's actual voice lines: a low-health warning followed by a recovery announcement.

## Features

- Chinese voice alert when Health, Hunger or Sanity falls below the warning line
- Escalated warning when a value becomes critically low
- Early trend warning: estimates whether a value will cross the warning line within 45 seconds based on the last 25 seconds of data
- Recovery voice when a value returns to the safe range
- Dusk announcement when the world transitions from day to dusk
- De-bounced: alerts need two consecutive 0.5s samples; there is no looping alert while a value stays low
- 7 independent settings: master voice, health, hunger, sanity, trend early warning, recovery, dusk
- Original icon, fully Chinese mod and configuration UI

## Installation

Subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3859724727), enable **饥荒语音生命助手** in the main-menu Mods screen, then restart/re-enter the game. Other players and servers do not need the mod.

For a manual install, extract the `dst_voice_assistant` folder from the [v1.3.1 release zip](releases/dst_voice_assistant_v1.3.1.zip) into the game's `mods/` folder and enable it.

## Default thresholds

| Stat | Warn below | Critical below | Recovery at/above |
|---|---:|---:|---:|
| Health | 55% | 25% | 65% |
| Hunger | 35% | 15% | 45% |
| Sanity | 35% | 15% | 45% |

Thresholds live in the `THRESHOLDS` table at the top of `dst_voice_assistant/modmain.lua`.

## Settings

`MASTER_ENABLE`, `ALERT_HEALTH`, `ALERT_HUNGER`, `ALERT_SANITY`, `TREND_EARLY`, `ANNOUNCE_RECOVERY`, `ANNOUNCE_DUSK`. Turning a stat off silences all of that stat's alerts, trend warnings and recovery lines. Apply changes and re-enter the game.

## Audio and implementation

- Chinese voice generated with the **official DeepSeek TTS** API, voice `stella`, 24 kHz
- **13 self-built FMOD event banks** (`.fev` + `.fsb`) built by this project with FMOD Designer 4.44.7 from its own `.fdp` projects; every event is a one-shot sound
- No audio or event files from other mods are included
- Original icon
- Values read from the client-side `ThePlayer.replica.health/hunger/sanity` percentages

## Compatibility and validation

Tested on Windows 11 with Simplified Chinese DST 43.29.189 (release 768736), including a launch alongside Combined Status 1.9.8 and Insight 6.0.7 with no Lua/Script errors. Offline Lua tests cover the alert state machine and all seven settings. English clients, dedicated servers/caves shards and all character/mod combinations were not exhaustively tested; the logic uses replica percentages and does not depend on a particular character's maximum health.

## License and credits

Copyright © 2026 沃夫冈. **All rights reserved.** Subscribing and playing this mod in Don't Starve Together is permitted; copying, modifying, translating, redistributing, republishing or commercial use without prior written permission is not. See [LICENSE.txt](LICENSE.txt).

DeepSeek, FMOD and Klei are named only to describe the tools or services used. This mod is not affiliated with or endorsed by those companies.
