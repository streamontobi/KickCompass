-- zhCN
local ADDON, ns = ...
if GetLocale() ~= "zhCN" then return end
local L = ns.L

L.READY               = "就绪"
L.NO_KICK             = "无打断"
L.MISSED              = "未命中"
L.UNKNOWN             = "未知"
L.CAST                = "施法"
L.LOCKED              = "框体已锁定。"
L.UNLOCKED            = "框体已解锁 – 拖动标题栏移动。"
L.TEST_ON             = "测试模式已开启。再次输入 /kcomp test 退出。"
L.TEST_OFF            = "测试模式已关闭。"
L.STATS_HEAD          = "本次副本的打断："
L.STATS_NONE          = "尚未记录任何打断。"
L.STATS_RESET         = "统计已重置。"
L.ROT_SET             = "打断顺序已设置：%s"
L.ROT_CLEAR           = "打断顺序已清除 – 下一位将自动选择。"
L.SCALE_SET           = "缩放：%.2f"
L.POS_RESET           = "位置已重置。"
L.KEY_DONE            = "钥石完成 – 打断："
L.OPT_LOCK            = "锁定框体"
L.OPT_FEED            = "显示打断记录"
L.OPT_NOKICK          = "隐藏没有打断技能的玩家"
L.OPT_SOLO            = "单人时也显示"
L.OPT_NEXT            = "高亮下一位打断者"
L.OPT_SCALE           = "缩放"
L.OPT_TEST            = "测试模式"
L.OPT_RESETPOS        = "重置位置"
L.KICK_NOW            = "打断！"
L.ALARM_ON            = "打断提醒已开启。"
L.ALARM_OFF           = "打断提醒已关闭。"
L.OPT_CASTS           = "显示敌方施法"
L.OPT_ALARM           = "显示打断提醒"
L.OPT_ALARM_IMP       = "仅限重要法术"
L.OPT_ALARM_SOUND     = "播放声音"
L.OPT_H_ALARM         = "打断提醒"
L.OPT_H_DISPLAY       = "显示"
L.OPT_SUB             = "队伍打断监控。将鼠标移到选项上查看详细说明。"
L.TIP_TEST            = "显示模拟队友、敌方施法和打断提醒。解锁框体后可拖动提醒。"
L.TIP_LOCK            = "解锁后可拖动标题栏移动监控框体。提醒可在测试模式中移动。"
L.TIP_FEED            = "在计时条下方显示谁打断了什么。~ 表示打断者为推测。"
L.TIP_NEXT            = "在下一位应打断的玩家周围显示金色边框。固定顺序：/kcomp rotation 名字1 名字2"
L.TIP_CASTS           = "在监控框体下方显示敌方施法。红色发光 = 重要法术（暴雪标记）。灰色带锁 = 无法打断。需要开启敌方姓名板。"
L.TIP_ALARM           = "当你的焦点（否则为目标）施放可打断的法术且你的打断已就绪时，屏幕中央显示大字“打断！”。使用固定顺序时仅在轮到你时显示。"
L.TIP_ALARM_IMP       = "仅对暴雪标记为重要的法术提醒（即在姓名板上发光的法术）。"
L.OPT_LIST            = "打断列表"
L.TIP_LIST            = "本赛季副本的打断列表。用箭头切换副本。也可输入：/kcomp list"
L.OPT_LIST_AUTO       = "在副本中显示打断列表"
L.TIP_LIST_AUTO       = "进入本赛季副本时自动打开打断列表。"
L.OPT_LIST_COMBAT     = "战斗中隐藏打断列表"
L.OPT_H_COLORS        = "施法颜色"
L.OPT_COLORS_RESET    = "默认"
L.COLOR_important     = "重要"
L.COLOR_ready         = "打断就绪"
L.COLOR_notready      = "打断冷却中"
L.COLOR_locked        = "无法打断"
L.COLOR_target        = "以你为目标"
L.TIP_COLOR_important = "暴雪标记为重要的法术（不打断会致命）。"
L.TIP_COLOR_ready     = "可以打断，且你的打断已就绪。"
L.TIP_COLOR_notready  = "可以打断，但你的打断正在冷却。"
L.TIP_COLOR_locked    = "无法打断。请改用昏迷或控制。"
L.TIP_COLOR_target    = "边框：该法术以你为目标。"
L.LIST_TITLE          = "打断列表"
L.LIST_NODATA         = "本赛季暂无数据。数据会随 KickCompass 更新一起提供。"
L.LIST_EMPTY          = "此副本暂无条目。"
L.LIST_FOOTER         = "数据：%s"
L.LIST_BLIZZ          = "星标：暴雪将此法术标记为重要，在施法列表中会自动发红光。"
L.LIST_NOBLIZZ        = "未被暴雪标记：在钥石中不会自动发光，请留意图标。"
L.PRIO_1              = "必须打断"
L.PRIO_2              = "应该打断"
L.PRIO_3              = "用昏迷 / 控制阻止"
L.HELP = {
    "|cff33ccffKickCompass|r 命令：",
    "/kcomp – 打开设置",
    "/kcomp lock | unlock – 锁定 / 移动框体",
    "/kcomp test – 开启/关闭测试模式",
    "/kcomp stats – 本次副本的打断",
    "/kcomp reset – 重置统计",
    "/kcomp scale 0.8 – 设置缩放",
    "/kcomp rotation 名字1 名字2 ... – 固定打断顺序（清除：/kcomp rotation clear）",
    "/kcomp resetpos – 重置位置",
    "/kcomp alarm – 打断提醒开/关",
    "/kcomp list – 副本打断列表",
}
L.DEMO_DUNGEON        = "示例副本"
L.DEMO_MOB_1          = "夜之守望者"
L.DEMO_MOB_2          = "虚空召唤者"
L.DEMO_MOB_3          = "荆棘编织者"
L.DEMO_NOTE_1         = "示例条目（测试模式）"
L.DEMO_NOTE_3         = "无法打断：请昏迷"
