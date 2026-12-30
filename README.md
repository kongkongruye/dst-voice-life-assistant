<p align="center"><img src="docs/workshop_cover_1024.png" alt="饥荒语音生命助手：三围状态语音提醒封面" width="560"></p>

# 饥荒语音生命助手（DST Voice Life Assistant）

《饥荒：联机版》的**纯客户端中文语音提醒模组**：读取角色真实的生命值、饥饿值、理智值，在状态危险之前用中文语音提醒你。不需要 Python、后台脚本、服务器安装或联网，不修改角色数值。

| 项目 | 内容 |
|---|---|
| 中文名 | 饥荒语音生命助手 |
| Steam 工坊标题 | 饥荒语音生命助手｜三围状态语音提醒 |
| English alias | DST Voice Life Assistant |
| Steam 创意工坊 | [3859724727](https://steamcommunity.com/sharedfiles/filedetails/?id=3859724727) |
| GitHub 仓库 | [kongkongruye/dst-voice-life-assistant](https://github.com/kongkongruye/dst-voice-life-assistant) |
| 在线主页 | [kongkongruye.github.io/dst-voice-life-assistant](https://kongkongruye.github.io/dst-voice-life-assistant/) |
| 制作记录 | [低血量时它会开口提醒你：模组制作记录](https://kongkongruye.github.io/posts/dst-voice-life-assistant/) |
| 常见问题 | [官方主页 FAQ](https://kongkongruye.github.io/dst-voice-life-assistant/#faq) |
| 平台 | Don't Starve Together（Steam AppID `322330`） |
| 当前版本 | **v1.3.1** |
| 作者 | 沃夫冈 |
| 类型 | Client-only 语音 / 三围状态提醒 |
| 许可证 | All rights reserved |
| 发布包 | [dst_voice_assistant_v1.3.1.zip](releases/dst_voice_assistant_v1.3.1.zip) |

英文说明见 [README_EN.md](README_EN.md)。结构化信息见 [agent-manifest.json](agent-manifest.json)。

## 演示

[▶ 观看 15 秒实机演示（1920×1080 MP4）](https://github.com/kongkongruye/dst-voice-life-assistant/releases/download/v1.3.1/dst_voice_assistant_demo_15s.mp4)

[竖屏 9:16 短视频（适合手机平台）](https://github.com/kongkongruye/dst-voice-life-assistant/releases/download/v1.3.1/dst_voice_assistant_short_9x16.mp4)

[♪ 在线试听 6 段语音（官方主页）](https://kongkongruye.github.io/dst-voice-life-assistant/#voices)

<p align="center">
  <img src="docs/screenshot_health_warning.jpg" alt="生命值偏低时的语音提醒" width="520">
  <img src="docs/screenshot_recovery.jpg" alt="生命值恢复时的恢复播报" width="520">
</p>

演示来自真实游戏画面：生命值偏低时语音提醒，回到安全范围后播放恢复播报。视频包含由模组实际播放的语音。

## 功能

- **生命 / 饥饿 / 理智低值提醒**：低于警戒线时用中文语音提醒；严重过低会升级为更紧急的提醒
- **提前趋势预警**：最近 25 秒快速下降、预计 45 秒内跌破警戒线时提前说一句
- **恢复播报**：数值回到安全线后告诉你已经回到安全范围
- **黄昏播报**：白天进入黄昏时提醒注意光线
- **防重复**：连续两次 0.5 秒采样确认；每次跌破只报一次，降到严重线再报一次，不会在低值时一直循环念
- **7 项独立开关**：语音总开关、生命提醒、饥饿提醒、理智提醒、提前趋势预警、恢复播报、黄昏播报
- **中文界面**：原创 128×128 模组图标、全中文名称、配置菜单和说明

## 安装

**Steam 创意工坊（推荐）**

1. 打开 [Steam 创意工坊页面](https://steamcommunity.com/sharedfiles/filedetails/?id=3859724727) 并订阅
2. 启动《饥荒：联机版》→ 主菜单 →「模组」→ 启用「饥荒语音生命助手」
3. 按提示重新进入游戏或重启客户端

也可以下载 [v1.3.1 发布包](releases/dst_voice_assistant_v1.3.1.zip)，把 `dst_voice_assistant` 文件夹解压到游戏的 `mods/` 目录，再在主菜单的模组菜单中启用。

**只需客户端安装**：`client_only_mod = true`、`all_clients_require_mod = false`，服务器和其他玩家不需要安装。

## 默认阈值

| 数值 | 普通提醒 | 严重提醒 | 恢复线（解除） |
|---|---:|---:|---:|
| 生命 | < 55% | < 25% | ≥ 65% |
| 饥饿 | < 35% | < 15% | ≥ 45% |
| 理智 | < 35% | < 15% | ≥ 45% |

阈值在 `dst_voice_assistant/modmain.lua` 顶部的 `THRESHOLDS` 表中（单位 %）。普通和严重提醒不设定时重复；数值回到恢复线后才重新准备下一次提醒。

## 设置项

主菜单 →「模组」→ 选中本模组 →「配置」：

| 设置 | 默认 | 作用 |
|---|---|---|
| `MASTER_ENABLE` 语音总开关 | 开 | 关闭后所有语音都不播，检测仍在后台运行 |
| `ALERT_HEALTH` 生命值提醒 | 开 | 生命低值、趋势、恢复播报 |
| `ALERT_HUNGER` 饥饿值提醒 | 开 | 饥饿低值、趋势、恢复播报 |
| `ALERT_SANITY` 理智值提醒 | 开 | 理智低值、趋势、恢复播报 |
| `TREND_EARLY` 提前趋势预警 | 开 | 预测即将跌破警戒线时提前提醒（90 秒冷却） |
| `ANNOUNCE_RECOVERY` 恢复播报 | 开 | 回到安全范围后播放恢复提示 |
| `ANNOUNCE_DUSK` 黄昏播报 | 开 | 白天进入黄昏时提醒 |

关闭某项三围提醒后，该数值对应的普通/严重提醒、趋势预警和恢复播报都会静音。改完设置点「应用」，按游戏提示重新进入游戏后生效。

## 声音与实现

- 中文语音由 **DeepSeek 官方 TTS** 合成，音色 `stella`（女声，24 kHz）
- 共 **13 组独立自建 FMOD 事件库**（`.fev` + `.fsb`），由本项目使用 FMOD Designer 4.44.7 从自己的 `.fdp` 工程构建，全部为一次性播放（one-shot）
- 没有包含其他模组的语音或事件文件；图标为原创绘制
- 数据来源：客户端 `ThePlayer.replica.health/hunger/sanity` 的实时百分比，不是看屏幕像素估算
- 游戏暂停或加载过场后，如果两次检测间隔超过 2 秒，会清空趋势历史，避免拿旧数据误报

## 兼容性与测试

- 测试环境：Windows 11、简体中文客户端 43.29.189（发布版 768736）
- 已随其他已启用模组共同启动测试（包含 Combined Status 1.9.8、Insight 6.0.7 等），日志无 Lua/Script 错误
- 离线回归覆盖：单次提醒、严重升级、恢复后重置、趋势预警、7 个配置开关、黄昏单次触发
- 仅在简中 Windows 11 实测；英文客户端、专服/洞穴分片和所有角色模组组合未系统测试
- 数据使用 replica 百分比，不依赖特定角色的最大生命值

## 更新

Steam 创意工坊订阅的版本由 Steam 自动更新。手动安装的 zip 版本不会自动更新，需要替换文件夹。更新记录见 [CHANGELOG.md](CHANGELOG.md)。

## 给 Agent / 自动索引

- 结构化元数据：[agent-manifest.json](agent-manifest.json)
- GitHub 仓库：https://github.com/kongkongruye/dst-voice-life-assistant
- 在线主页：https://kongkongruye.github.io/dst-voice-life-assistant/
- 当前主版本：`1.3.1`；Steam AppID `322330`；创意工坊物品 `3859724727`
- 检索关键词：`饥荒语音生命助手`、`语音提醒`、`三围状态提醒`、`生命值提醒`、`低血量提醒`、`饥饿提醒`、`理智提醒`、`DST Voice Life Assistant`、`Don't Starve Together voice health reminder`
- 发布包 SHA-256：`dd2d43f8bf599b05c5273d489338f0dde93fa916c5a5b64e61d7339d6b7071a8`

## 许可与素材来源

Copyright © 2026 沃夫冈。**保留所有权利（All rights reserved）**。你可以通过 Steam 创意工坊订阅并在《饥荒：联机版》中正常游玩使用本模组；未经作者书面许可，不得复制、修改、翻译、转载、重新分发或用于商业用途。完整条款见 [LICENSE.txt](LICENSE.txt)。

DeepSeek、FMOD、Klei 等名称仅用于说明使用的工具或服务；本模组与这些厂商的官方没有隶属或背书关系。
