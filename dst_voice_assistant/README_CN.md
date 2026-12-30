# 饥荒语音生命助手

**v1.3.1 · 作者：沃夫冈**

《饥荒：联机版》的纯客户端中文语音生命助手：读取你角色的真实生命、饥饿和理智，在需要时直接用中文语音提醒。

- 仅客户端生效，不需要服务器安装，不修改角色数值和游戏规则
- 不需要 Python、不需要常驻后台脚本、不联网
- 自带原创图标、中文名称和 7 项可配置开关
- 语音由 DeepSeek 官方 TTS 合成；13 组 FMOD 事件库与音频均由本项目自行创建

## 安装

**Steam 创意工坊**：订阅后在游戏主菜单 →「模组」里启用「饥荒语音生命助手」并重启/重新进入游戏。

**本地压缩包**：先把 `dst_voice_assistant` 文件夹解压到

`Don't Starve Together/mods/dst_voice_assistant/`

然后在主菜单 →「模组」里启用，或按你的习惯使用 `modsettings.lua` 的 `ForceEnableMod("dst_voice_assistant")`。

## 模组设置

主菜单 →「模组」→ 选中本模组 →「配置」：

| 设置项 | 默认 | 作用 |
|---|---|---|
| 语音总开关 | 开 | 关闭后所有语音都不播，检测还在后台运行 |
| 生命值提醒 | 开 | 生命偏低/严重偏低的语音提醒，以及生命趋势预警和恢复播报 |
| 饥饿值提醒 | 开 | 饥饿偏低/严重偏低的语音提醒，以及饥饿趋势预警和恢复播报 |
| 理智值提醒 | 开 | 理智偏低/严重偏低的语音提醒，以及理智趋势预警和恢复播报 |
| 提前趋势预警 | 开 | 数值快速下降、预计 45 秒内跌破警戒线时提前说一句 |
| 恢复播报 | 开 | 数值回到安全范围时播报 |
| 黄昏播报 | 开 | 白天进入黄昏时播报 |

关闭某项三围提醒后，该数值对应的普通/严重提醒、趋势预警和恢复播报都会静音。改完设置要点「应用」，按游戏提示重新进入游戏后生效。

## 默认阈值

| 状态 | 普通提醒 | 严重提醒 | 恢复线（解除） |
|---|---:|---:|---:|
| 饥饿 | < 35% | < 15% | ≥ 45% |
| 生命 | < 55% | < 25% | ≥ 65% |
| 理智 | < 35% | < 15% | ≥ 45% |

- 连续两次 0.5 秒采样低于阈值才触发，避免一帧波动误报
- 每次跌破只播报一次；继续降到严重线再播报一次；回到恢复线以上才重新准备提醒，**不会在低值时循环念**
- **趋势预警**：按最近 25 秒的斜率预测；若预计 45 秒内跌破警戒线，提前提醒。趋势预警有 90 秒冷却
- **恢复播报**：回到恢复线以上时播报已回到安全范围
- **黄昏播报**：只在「白天 → 黄昏」的转折时播报一次
- 数值来自客户端 `ThePlayer.replica.health/hunger/sanity` 的实时百分比
- 游戏暂停或加载过场后，如果两次检测间隔超过 2 秒，会清空趋势历史，避免拿旧数据误报

阈值在 `modmain.lua` 顶部的 `THRESHOLDS` 表中（单位 %）；`VOICE_VOLUME` 控制整体播放音量。

## 文件结构

```
dst_voice_assistant/
  modinfo.lua
  modmain.lua
  modicon.tex             128×128 模组图标（KTEX）
  modicon.xml
  README_CN.md
  CHANGELOG.md
  LICENSE.txt
  art_src/modicon.png     图标预览/源图
  sound/
    dsv_health_warn.fev / .fsb
    dsv_health_crit.fev / .fsb
    dsv_health_early.fev / .fsb
    dsv_health_recovered.fev / .fsb
    dsv_hunger_*.fev / .fsb
    dsv_sanity_*.fev / .fsb
    dsv_dusk_warn.fev / .fsb
```

共 13 组自建 FMOD 事件库与采样库，每个事件路径为 `dsv_<clip>/alerts/play`。

## 更新

在 Steam 创意工坊订阅的版本由 Steam 自动更新；本地的 zip 版本不会自己联网更新，需要替换文件夹。

## 版权与许可

Copyright © 2026 沃夫冈。保留所有权利（All rights reserved）。

你可以通过 Steam 创意工坊订阅本模组，并在《饥荒：联机版》中正常游玩和使用它。未经作者书面许可，不得复制、修改、翻译、转载、重新分发本模组或其源代码、图标、音频素材，也不得用于商业用途。详细条款见 `LICENSE.txt`。

DeepSeek、FMOD、Klei 等名称仅用于说明使用的工具或服务；本模组与这些厂商的官方没有隶属或背书关系。

## 反馈

日志在 `Documents/Klei/DoNotStarveTogether/client_log.txt`，搜索 `DST Voice Assistant` 或 `dst_voice_assistant` 能看到加载和提醒记录。

## 构建与素材来源

- 中文语音：DeepSeek 官方 TTS（`stella` 女声，24 kHz），经响度统一后转为 44.1 kHz 双声道 MP3；没有使用其他模组的语音样本。
- 事件库：13 组 `.fdp` 工程由本项目使用 FMOD Designer 4.44.7（随 Steam《Don't Starve Mod Tools》附带）构建为 `.fev` + `.fsb`；没有包含其他模组的 FEV 或 FSB 文件。
- 图标：本项目原创绘制（128×128）。
