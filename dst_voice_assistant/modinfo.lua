name = "饥荒语音生命助手"
description = "饥荒联机版客户端语音生命助手：读取真实三围，用 DeepSeek 中文语音提醒生命/饥饿/理智偏低、趋势预警、恢复和黄昏。仅客户端生效，不修改数值，无需服务器安装。"
author = "沃夫冈"
version = "1.3.1"

icon = "modicon.tex"
icon_atlas = "modicon.xml"

api_version = 10
dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
shipwrecked_compatible = false
hamlet_compatible = false

all_clients_require_mod = false
client_only_mod = true

server_filter_tags = {}
priority = 0

local ON_OFF = {
    { description = "开启", data = true },
    { description = "关闭", data = false },
}

configuration_options = {
    {
        name = "MASTER_ENABLE",
        label = "语音总开关",
        hover = "关闭后不播放任何语音提醒，数值检测仍在后台运行。",
        options = ON_OFF,
        default = true,
    },
    {
        name = "ALERT_HEALTH",
        label = "生命值提醒",
        hover = "生命值过低或严重过低时语音提醒，并包含生命的趋势与恢复播报。",
        options = ON_OFF,
        default = true,
    },
    {
        name = "ALERT_HUNGER",
        label = "饥饿值提醒",
        hover = "饥饿值过低或严重过低时语音提醒，并包含饥饿的趋势与恢复播报。",
        options = ON_OFF,
        default = true,
    },
    {
        name = "ALERT_SANITY",
        label = "理智值提醒",
        hover = "理智值过低或严重过低时语音提醒，并包含理智的趋势与恢复播报。",
        options = ON_OFF,
        default = true,
    },
    {
        name = "TREND_EARLY",
        label = "提前趋势预警",
        hover = "数值快速下降、预计很快跌破警戒线时，提前播报一句。",
        options = ON_OFF,
        default = true,
    },
    {
        name = "ANNOUNCE_RECOVERY",
        label = "恢复播报",
        hover = "数值回到安全范围时播报恢复。关闭后只保留低值与趋势提醒。",
        options = ON_OFF,
        default = true,
    },
    {
        name = "ANNOUNCE_DUSK",
        label = "黄昏播报",
        hover = "白天进入黄昏时播报一次提醒。",
        options = ON_OFF,
        default = true,
    },
}
